---
name: regolith-i3-no-ubuntu
description: Regolith (i3) no Ubuntu 26.04 (X11) e o handoff para a máquina do trabalho (24.04, 3.5 instalado em 2026-12-14): ajustes do desktop, da polybar e do teclado.
type: plan
cards: []
repos: [dotfiles]
tags: [regolith, i3, desktop, ubuntu, dotfiles]
updated: 2026-12-18
status: ativo
---

# Regolith (i3) no Ubuntu

## Objetivo
Rodar o Regolith (i3) no Ubuntu 26.04 desta máquina e manter o desktop (barra,
notificações, atalhos, teclado) ajustado ao uso do dia a dia.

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

### 2ª rodada (2026-12-10)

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
  `Xresources`): `super+space` = rofi janelas (`listpick-wide`), `super+r` = rofi apps
  (drun, `launcher.rasi`), `super+p` = powermenu do dotfiles. Para liberar as teclas, o
  ilia apps foi para **`super+F12`** (`wm.binding.launcher.app`) e o **resize mode** para
  **`super+shift+r`** (`wm.binding.resize_mode`; era `super+u` e, antes dele, o `super+r`
  clássico do Regolith — o "r" de [R]esize é a memória muscular). Como o
  `super+shift+r` era o "Refresh Session" (`regolith-look refresh`), o refresh foi para
  **`super+alt+r`** (`wm.binding.refresh`). O **`super+e`** (`rofi -show run`, binários do
  PATH) **saiu em 2026-12-16**: casa só com o nome do binário e não aceita argumento —
  um terminal resolve (o `i3/scripts/rofi-launcher.sh` ficou só com o `apps`).
  `super+ctrl+space` (ilia windows) e `super+shift+space` (ilia terminal) seguem como o
  Regolith os define.
- **`Print` = flameshot vs. gnome-flashback (2026-12-16)**: o `gnome-flashback-media-keys` (que
  o `exec` do i3 sobe, `/usr/libexec/gnome-flashback-media-keys`) segura o `Print` pelo schema
  `org.gnome.gnome-flashback.keybindings` e **disputa o grab** com o
  `bindsym Print exec flameshot gui` do dotfiles. Quando o daemon ganha, a tecla só "pisca a
  tela" (salvando em `~/Pictures/Screenshot from …png`) e o flameshot nunca dispara — sem nada
  no journal. Sintoma que datou a virada: o flameshot salvou pela última vez às **11:03** e às
  **15:14** o `Print` já era do flashback. Fix: `gsettings set
  org.gnome.gnome-flashback.keybindings screenshot '[]'` (o valor era o **default do schema**, e
  o override fica no dconf), `i3-msg reload` (o i3 pega a tecla) e reiniciar o daemon. Os outros
  atalhos do flashback (`Shift+Print`/`Alt+Print`/`Ctrl+Print`) seguem — não brigam com o
  `super+*` do i3. Diagnóstico: `i3-msg -t subscribe -m '["binding"]'` + `xdotool key Print`
  (o evento prova se a tecla chega no i3). Runbook §8.2 e a armadilha no §9.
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


### 3ª rodada (2026-12-10, polybar + teclado)

- **Glifos da polybar**: quando o caractere não existe na fonte, a polybar **descarta**
  (`Dropping unmatched character …`), sem quadradinho e sem fallback — o módulo fica
  sem ícone. Varredura dos PUA do `polybar/config` + teste com `convert -font` acharam
  8 mortos e trocaram por equivalentes que existem na `FiraMono Nerd Font`:
  CPU `U+F85A`→`U+F4BC`; volume mudo `U+FA80`→`U+F075F`; wifi `U+FAA8`→`U+F1EB` e
  `U+FAA9`→`U+F05AA`; `ramp-volume-2` `U+FA7D`→`U+F028`; BT fone `U+F025` (conectado, `md-headphones`) e `U+F07CE`
  (`md-headphones_off`, fone com barra), mouse `U+F037D`/`U+F037E`,
  teclado `U+F030C`/`U+F0310`. Log final: **0 drops**.
- **Memória (RAM) sem ícone**: na verdade era o **CPU** (o pente de RAM aparecia). O
  ícone do RAM estava no `label` (fonte `Input`, pelo `label-font`), o do CPU no
  `format`. Agora os dois ficam no `format` (desenhados com a `font-0` da barra).
- **Ícones dos dispositivos BT "fixos"** — duas causas somadas:
  1. os glifos de *desconectado* originais não existiam na fonte (descartados → parecia
     que nunca mudava);
  2. `bt-device-status.sh` usava `printf` **sem `\n`** no ramo conectado, e módulo cujo
     conteúdo é **só o ícone** não é desenhado pela polybar (provável leitura por linha).
     Corrigido com `\n` no `printf`.
- **Módulo do mouse vazio/intermitente**: `solaar show` leva **6–9 s** e o
  `interval = 5` matava o comando antes de sair. `interval = 30`.
  Na 4ª rodada subiu para **120s** (ver abaixo).
- **Typos de config** que apareciam como erro no log: `${colors.bg}` →
  `${colors.background}` (module/power), `${colors.backgroud-alt}` →
  `${colors.background-alt}` (battery) e `content` → `format` (power, deprecado).
- **Interfaces de rede por env** (decisão do Dalton): `[configs]` agora usa
  `${env:WIFI_INTERFACE:}` / `${env:WIRED_INTERFACE:}`; o `i3/scripts/i3-polybar-reload.sh`
  detecta `wl*`/`en*` no `/sys/class/net` **só se** a variável não vier do ambiente.
  Motivo: os nomes mudam por máquina (aqui `wlp2s0`/`enp3s0`; no config antigo
  `wlp0s20f3`/`enp0s31f6`, que deixavam os dois módulos **desabilitados**).
- **Teclado — mapas**: a fonte da verdade é o **gsettings**
  (`org.gnome.desktop.input-sources`); o `gnome-settings-daemon` aplica no XKB.
  Hoje: `us+alt-intl` e `de` (o XKB tem um 3º grupo `us` que o gsettings **não**
  alcança — `current=2` é ignorado). O `i3/scripts/setxkbmap.sh` (us,br) ficou sem uso.
- **Teclado — atalho**: `super+m` → `i3/scripts/xkb-cycle.sh` (lê `sources`/`current` do
  gsettings, cicla e notifica "Layout: us (alt-intl)" / "Layout: de"). O módulo
  `keymap` da polybar mostra `us`/`de` sozinho.
- **`super+k` não serve — causa achada**: o Regolith já usa `super+h/j/k/l` como
  **foco** (`bindsym $mod+$wm.binding.up focus up`, e `$wm.binding.up` = `k`). Por isso
  o i3 acusa `Duplicate keybinding` (`state mask 0x40 with keysym k`) e abre o
  i3-nagbar, descartando o bind. Também duplicam: `b` (bluetooth) e `grave` (próximo
  workspace livre). **Lição:** atalho definido via variável (`$wm.binding.*`) não
  aparece num `grep '$mod+k'` no config — o jeito barato de ver o mapa real é resolver
  o config:

  ```sh
  # inline: set_from_resource -> set <valor do xrescat ou o default>, includes inlinados
  python3 - <<'EOF'
  import glob, os, re, subprocess
  out = []
  def xres(k, d):
      v = subprocess.run(['xrescat', k], capture_output=True, text=True).stdout.strip()
      return v or d
  def walk(p, depth=0):
      if depth > 10: return
      for line in open(p, errors='replace'):
          s = line.rstrip('\n')
          m = re.match(r'\s*include\s+(.+?)\s*$', s)
          if m:
              for inc in sorted(glob.glob(os.path.expandvars(os.path.expanduser(m.group(1))))):
                  walk(inc, depth + 1)
              continue
          m = re.match(r'\s*set_from_resource\s+(\$\S+)\s+(\S+)\s+(.*)$', s)
          if m:
              out.append(f'set {m.group(1)} {xres(m.group(2), m.group(3).strip())}')
              continue
          out.append(s)
  walk('/etc/regolith/i3/config')
  print('\n'.join(out))
  EOF
  ```
  (com esse config resolvido o `i3 -C` reproduz o erro — e nele os `bindsym` mostram a
  tecla de verdade). Ficou `super+m`.
- **`click-left` no módulo keymap**: não deu para validar (clique na barra não disparava
  na geometria nova) → **removido**; só o atalho.
- **`super+v` desligado**: o Regolith traz `split vertical` em `super+v`
  (`wm.binding.split_v: v`), redundante com o `super+Backspace` (`split toggle`) que o
  Dalton usa. Neutralizado no `Xresources` com `wm.binding.split_v: **F35**`.
  **Não** usar `NoSymbol`: ele desliga o bind, mas o i3 loga
  `Could not translate string to key symbol` a cada reload (e log de config sujo é
  ruído que esconde erro de verdade). `F35` é keysym válido e não existe no teclado,
  então o bind nunca dispara e o log fica limpo.
  Conferido com `i3-msg -t subscribe -m '["binding"]'`: `super+v` não gera evento,
  `super+g` segue em `split horizontal` e `super+Backspace` em `split toggle`.
- **Display mudou no meio da sessão**: HDMI-1 desconectado e **eDP-1 (1920x1080)**
  virou primary; o root segue **4480x1080** (área morta à direita — prints saem com
  4480 de largura). A barra redimensionou sozinha.


### 4ª rodada (2026-12-12: tray, solaar, fone, scratchpad, foco e cliques)

- **Órfãos da polybar (2026-12-12)**: `pkill -9 polybar` **não** mata os filhos, então
  cada restart deixava os módulos de longa duração rodando (loops e, no caso da
  impressora, conexão MQTT aberta). E dois `i3-polybar-reload.sh` concorrentes subiam
  **duas** polybars. Correção no próprio `i3-polybar-reload.sh`: `flock` **antes** do
  `pkill` (o segundo reload sai sem matar nada) e `pkill -f` nos scripts longos
  (`battery-health.sh`, `bambu-status.sh`) antes de subir a nova instância. Testado com
  dois reloads simultâneos: 1 script, 1 polybar, 1 árvore do módulo.

- **Status da Bambu Lab P1S na barra (2026-12-12)**: `module/bambu-status` +
  `i3/scripts/bambu-status.sh` têm três estados: imprimindo (`gcode_state = RUNNING`) ->
  `🖨 <tempo> <camada>/<total>` (ex.: `58m 555/876`); online e parada (`IDLE`/`FINISH`/
  pausa) -> só o ícone `🖨`; offline -> invisível (módulo no grupo condicional). Fonte: MQTT local da
  impressora — descoberta sem perguntar nada: **porta 8883** aberta na LAN e o **serial**
  no CN do certificado (`01P00C630601760`, emissor `O=BBL Technologies`); IP
  `192.168.5.165`. Segredos fora do repo: `~/.config/bambu/printer.env` (600, com
  `BAMBU_HOST/SERIAL/CODE`) e `~/.config/bambu/bbl-ca.pem`.

  Pegadinhas: (a) `mosquitto_sub --insecure` **não** pula a validação da cadeia no
  mosquitto 2.x — precisa de `--cafile` com o CA da Bambu, extraído da própria impressora
  (`openssl s_client -showcerts` e ficar com o 2º cert); (b) a impressora manda
  **atualizações parciais**, então o script pede `{"pushing":{"command":"pushall"}}` em
  `device/<serial>/request` ao conectar e a cada 2 min (é de onde vem o
  `total_layer_num`); (c) se cair, o `tail = true` faz a polybar reiniciar o script;
  (d) **não** usar tab como `IFS` no `read` — tab é IFS "branco", o `read` come as
  pontas e o campo da esquerda vazio "herdava" o valor do vizinho (`\t435\t` virava
  `e=435`), o que fazia o módulo piscar/apagar; o script separa com `|`.

  O módulo **entrou no ar** nesta máquina em 2026-12-15: `mosquitto-clients` instalado
  (2.0.18) e `~/.config/bambu/printer.env` + `bbl-ca.pem` criados (o CA vale até **2032**).
  Aí apareceu a pegadinha (e), e ela é do **cartão**, não do módulo: a impressora
  **recusa ou não responde** a conexões novas de vez em quando (~1 em 10, medido com 10
  conexões curtas seguidas — o módulo já segura uma permanente) e o `mosquitto_sub` sai
  **calado**; como o cartão abre **uma** conexão só, ele dizia "offline" com a impressora
  no ar (1 em 3 no teste). Fix (`dd9d0e2`): **3 tentativas**, cada uma com `timeout 6` —
  e o `timeout` é o que impede o pior caso de virar minutos (sem ele, uma impressora
  desligada prendeu o `mosquitto_sub` no TCP e o cartão levou **405 s** para dizer
  offline; com ele, 19 s). Validado: 10/10 cartões ok com a impressora no ar, offline
  honesto em 19 s e o harness do Netskope (mesmo arquivo) segue verde.

- **Próximo workspace livre em `super+comma` (2026-12-12)**: o Regolith tem três ações
  em `i3/config.d/40_next-workspace`, e a assimetria das chaves importa:
  `wm.binding.next_free` e `move_next_free` carregam **a combinação inteira**
  (`grave` / `Shift+grave`), mas `take_next_free` carrega **só a tecla** porque o
  `bindsym` fixa `$mod+$alt`. Resultado com Xresources: `super+comma` (ir),
  `super+shift+comma` (manda e fica) e `super+alt+comma` (manda e acompanha). Cheguei a
  criar um bind próprio em `Shift+Ctrl+comma` para o carry, testei e **removi** — duas
  teclas para a mesma ação, e o nativo já cobre. Teste com janela descartável
  (`xmessage`) conferindo `get_workspaces` (foco) e `get_tree` (onde a janela foi).

- **Bateria baixa (2026-12-12)**: um limite só, `battery.low-at` no Xresources, alimenta
  as duas pontas: o `low-at` do `module/battery` (o módulo **não** tem `warn-percentage`
  — quem existe desde a 3.6 é `low-at` + `format-low`) e o `i3/scripts/battery-alert.sh`,
  que notifica pelo xfce4-notifyd e **repete a cada 5 min** enquanto a bateria estiver
  abaixo do limite e descarregando. Detalhes: `notify-send -r 4242` para a nova
  substituir a anterior (sem empilhar), `flock` para instância única, e
  `BATT_PATH`/`AC_PATH`/`REPEAT`/`INTERVAL` para testar com sysfs falso.
  O `battery-health.sh` ganhou o **terceiro estado** na underline (`polybar.alert`
  quando `capacity <= battery.low-at`), senão ele ficava cinza ao lado de um bloco
  vermelho. Teste real em 2026-12-12: limite em 98, desconectou, os dois blocos
  ficaram vermelhos e a notificação saiu; depois o limite voltou para 25.
  **Pegadinha do `format-low`**: o padding é **por formato** (`format-<estado>-padding`),
  e o `format-low` não tinha — o bloco encolhia 27px e o ícone encostava no módulo de
  RAM (o Dalton viu no print). Ficou `format-low-padding = 1` + o espaço duplo do
  `format-discharging`, então a largura do bloco é 126px nos dois estados.
- **`exec_always` não roda no `i3-msg reload` aqui**: testado com um `touch` (inclusive
  dentro de um partial que já existia) — nada acontece no reload. Por isso o
  `85_battery_alert.conf` usa `exec` e o daemon só sobe no start da sessão.

- **Split da janela em foco na barra (2026-12-12)**: `i3/scripts/split-status.sh` +
  `module/split-status` (custom/script, `tail = true`) em `modules-left`, **antes** do
  `xwindow` (posição fixa: o ícone não anda quando o título muda de tamanho). Lê o
  `layout` do container *pai* do nó focado via `i3-msg -t get_tree | jq` e assina o IPC
  (`window`/`binding`/`workspace`) — o `binding` é o que faz o `super+Backspace`
  (split toggle) atualizar, já que trocar o split não emite evento de árvore. Glifos:
  `splith` → `md-view_column` (U+F056D), `splitv` → `md-view_agenda` (U+F056A), tabbed/
  stacked → `md-layers` (U+F0328). Evitar os `md-arrow_split_*`: a convenção é a linha
  divisória, o inverso do i3. Detalhe: `#!/bin/sh` no Ubuntu é dash, que **não** aceita
  `printf '\uXXXX'` — os glifos vão literais no arquivo.

- **Paleta da polybar no Xresources (2026-12-12)**: as cores saíram do `[colors]` e
  foram para `i3/regolith/Xresources` (chaves `polybar.background`, `.highlight`,
  `.foreground`, `.foreground-alt`, `.alert`, `.warn`, `.ok`). O config referencia com
  `= ${xrdb:polybar.x:#fallback}` (funciona em valor de cor, inclusive dentro de
  `[colors]` — provado trocando a listra para `#123456` via xrdb) e o
  `battery-health.sh` lê pelo `xrescat`. Motivo de não passar por argumento: a polybar
  **não** expande `${colors.*}`/`${xrdb:...}` dentro do `exec` (chega literal no
  `/bin/sh`). Custo: mudar cor exige `xrdb -merge` + reload.
- **Espaçamento dos módulos (2026-12-12)**: a polybar **remove whitespace das bordas**
  de um valor de config, então `format-connected = <ícone> ` não alarga o bloco. Para
  o espaço valer, ele tem que ficar entre elementos (`<ícone> <label>`, com label
  vazio) ou vir da saída do script (o caso dos BT, onde `"<ícone> "` funcionou).
  Medido por pixel: módulos de um glifo só estavam com 27px (margem direita 1–5px) e
  agora ficam em 36px, junto com a bateria (36) e os de texto (63).

- **Listra de fundo dos módulos (2026-12-12)**: a polybar 3.7.2 não tem
  alternância nativa (nem `separator` — conferido em `strings $(command -v polybar)`);
  quem alterna é o `format-background` de cada módulo. **Fato que decide o desenho:**
  módulo **sem conteúdo não desenha nada** — nem o fundo (teste com `#ff0000` no
  `wired-network` sem cabo) nem a margem (com `module-margin-right = 5` o vão em volta
  dele não dobra). Logo, alternar por posição (à mão ou por gerador) quebra quando um
  condicional está vazio: dois vizinhos ficam com a mesma cor. Solução aprovada pelo
  Dalton: os condicionais (`gpg-key-status`, `next-spacex-launch`, `battery-health`,
  `wired-network`) ficam na **ponta esquerda e sem cor**, e a listra alterna só na
  sequência sempre visível. Blocos colados (sem `module-margin`); tom único em
  `[colors] highlight = #3f3f3f`, apontado tanto pela listra quanto pelo
  `module/i3 label-focused-background` (mesma cor do workspace focado, conferida por
  pixel na tela).

- **System tray desligada**: os dois ícones coloridos que apareciam depois do
  powermenu eram **clientes da tray**, não módulos: `indicator-solaar` (bateria do
  MX) e `nm-applet` (rede azul). Saíram comentando `tray-position` no
  `polybar/config`; sobra o aviso de chave deprecada. A rede já está em
  `wired/wireless-network` e a bateria do mouse no `logitech-m720-status`.
- **Solaar sem autostart**: o daemon (`solaar --window=hide`, ~100 MB) só existia
  para o ícone da tray. Override em `desktop/autostart/solaar.desktop`
  (`Hidden=true` + `X-GNOME-Autostart-enabled=false`, linkado no `install.conf.yaml`,
  explicado no `desktop/README.md`). `solaar show` funciona sem o daemon (~4 s),
  então a bateria do mouse continua na barra — por isso o `interval` do módulo foi
  de 30s para **120s**.
- **Glifo do fone cortado — achado pela tabela de nomes**: eu tinha escolhido
  `U+F02CD`, que **não** é "off" e sim `md-headphones_settings` (os tracinhos eram a
  engrenagem); `U+F02CF` é `md-headset_dock`. Os "cortados" de verdade são
  `U+F02D0` (`md-headset_off`) e `U+F07CE` (`md-headphones_off`) — o segundo é o que
  está em uso. A fonte **tinha** o glifo; não era problema de fonte faltando.

  Como identificar: as fontes CFF do Nerd Fonts (FiraMono `.otf`) têm `post` v3,
  **sem nomes de glifo**, então não dá para procurar por nome. Mas as TTF patcheadas
  na mesma versão (ex.: `/usr/share/fonts/truetype/robotomono/RobotoMonoNerdFont-Regular.ttf`)
  têm `post` 2.0 com os nomes — dá para ler `cmap`+`post` e listar `md-*`/`fa-*` com
  codepoint, e usar esse codepoint na FiraMono (a cobertura é a mesma).

- **Sinal de "carregando" no mouse (2026-12-12)**: o `bt-device-status.sh` recebe um
  4º argumento opcional (`ICON_CHARGING`) e, no ramo do Logitech, procura
  `BatteryStatus.(CHARGING|RECHARGING)` na saída do `solaar show`; quando casa, imprime
  `<icone> <sinal> <pct>%` (com espaço nos dois lados — colado no ícone ficava apertado).
  O sinal é o `U+F1425` (`md-power_plug_outline`, plugue em contorno): o `U+F0E7`
  (raio, o do `module/battery`) ficou grande demais a 11px — alternativas avaliadas:
  `U+F06D5` `md-flash_outline`, `U+F1E6` `fa-plug`, `U+F07E7` `md-power_socket_eu`.
  Testado com `solaar` falso no `PATH` (CHARGING → com sinal, DISCHARGING → sem).

- **Fone "sem o corte" com o fone conectado (2026-12-12)**: o que aparecia na barra
  não era o ícone de desconectado — era o **conectado** (`U+F025`) seguido de um `%`
  solto. Duas causas no `bt-device-status.sh`: (a) a bateria só era lida por
  `pactl list | grep battery`, que não responde para headset (o número vinha vazio e o
  `%%` do `printf` virava um `%` literal); o BlueZ já publica
  `Battery Percentage: 0x50 (80)` no `bluetoothctl info` — agora é a fonte primária,
  com `pactl` de fallback e **nada** impresso quando não há leitura; (b) o conteúdo era
  usado como *formato* do `printf` (`printf "${ICON}${BATT}"`), então qualquer `%` no
  texto era interpretado — virou `printf '%s\n'`. Diagnóstico: `bluetoothctl info`
  dizia `Connected: yes` + bateria 80% (o aparelho estava ligado/conectado, não
  desconectado).

- **Scratchpad "sem atalho" (2026-12-12)**: não faltava bind — o Regolith tem
  `super+ctrl+m` (`move to scratchpad`) e `super+ctrl+a` (`scratchpad show`, que
  **alterna** mostrar/esconder), ambos conferidos na sessão com
  `i3-msg -t subscribe -m '["binding"]'`. O que aconteceu é que as teclas antigas do
  Dalton (do i3 pré-Regolith, commits `fea3ab7`/`5598013`) foram **reaproveitadas**:
  `super+shift+minus` hoje é `gaps inner current minus 12` (`35_gaps`) e
  `super+shift+Return` é o launcher do Chromium. Decisão (2026-12-12): ficar com os
  defaults do Regolith e só documentar (runbook, tabela de armadilhas + checklist) —
  não vale gastar tecla para duplicar o que já existe. O toggle basta; **não**
  criamos um bind de "tirar do scratchpad e tilar".

- **Duas janelas com borda roxa depois de um `move down` (2026-12-12)**: sintoma
  relatado há tempos e reproduzido com dois `xmessage` lado a lado. O i3 escolhe a cor
  da borda em `src/x.c`: focado (ou dentro do focado) -> `client.focused`; **se a janela
  é a primeira da `focus_head` do pai** -> `client.focused_inactive`; senão
  `client.unfocused`. O `move down` num split horizontal **aninha a outra janela num
  container** (`workspace/splitv > [con/splith(B), A]`), então `B` é o primeiro filho do
  seu container e cai em `focused_inactive` mesmo com o container sem foco. No look
  **dracula**, `focused_inactive.border` é `color_purple` — o **mesmo** roxo de
  `focused` — e aí as duas janelas parecem focadas. (O `picom` com `inactive-dim 0.1`
  escurece a inativa em 10%: `#bd93f9` vira `#aa84e0`, ainda roxo.) Correção no
  `Xresources`: `wm.client.focused_inactive.color.{border,indicator,child_border}` =
  `#44475a` (a cor da `unfocused`). O override do usuário é merged **depois** do look
  (`load_regolith_xres`), então vence. Teste: amostrar o pixel da borda com `magick`;
  focado = `#bd93f9`, vizinho = `#44475a` escurecido. A cor de **tab/stack** não muda
  (o `background` do `focused_inactive` continua `color_base00`).

- **Clique nos blocos mostra detalhes (2026-12-12)**: `i3/polybar/scripts/module-detail.sh`
  (um `case` por assunto) manda uma notificação com o que não cabe na barra —
  bateria (upower: potência, saúde, tensão), Wi-Fi (`iw` + `ip`: SSID, IP, sinal,
  taxa), CPU (`/proc/stat` em 0,5 s + 2ª amostra do `top`: carga, uso, top 4), memória
  (`free` + `ps`: RAM/cache/swap, top 4 por RSS), áudio/mic (`pactl`) e relógio
  (data, semana, dia do ano). `-r` fixo por assunto: clicar de novo substitui o
  cartão. **Limitação do polybar 3.7.2**: `click-*` só é lido por `custom/script`,
  `custom/text` e (só middle/right) `pulseaudio`; `internal/*` **ignora** a opção.
  nesses, o clique vem por **action tag** no `format` (`%{A1:cmd:}...%{A}`) — e no
  `clock` precisa ficar no **`label`**, porque no `format` só a primeira palavra
  ficava clicável (testado varrendo o x com clique e `dbus-monitor`). Detalhes de
  áudio/mic no **clique direito** (no `sound` o esquerdo é o mute interno do
  polybar). Também: `format-full` da bateria tinha aspas para preservar o espaço
  final; com a action tag na frente as aspas apareciam na barra (removidas).

- **`i3-polybar-reload.sh` não recarregava (2026-12-12)**: o script rodava a polybar
  em **foreground**, então segurava o `flock` pelo tempo de vida da barra e **todo**
  reload seguinte saía no `flock -n` — a barra ficou presa na config das 14:13 e
  nenhuma mudança aparecia (foi assim que "o clique não fazia nada"). Correção: a
  polybar sobe em background com `9>&-` (fecha a cópia herdada do lock) e o script
  só solta o lock **depois** que a janela da barra existe. Tentativa anterior com
  `setsid` piorou: o `setsid` devolve na hora, o lock era solto cedo demais e
  apareceram **três polybars empilhadas** (y=1002/1028/1054 — cada uma ocupa um dock,
  empurrando as outras para cima). Verificado com reloads sequenciais e dois
  simultâneos: sempre 1 polybar, 1 janela.

- **Handoff reestruturado para outra máquina (2026-12-12)**: o runbook deixou de
  ser "receita desta máquina" e virou **parametrizado**: §1 pré-voo (bloco de
  comandos que descobre distro/codename, Regolith instalado e versão, X11, browser
  snap×deb×stub, bateria, interfaces, fonte, ferramentas), §2 matriz de variantes
  (24.04 `noble` × 26.04 `resolute`, 3.4 × 3.5, browser, look, Wayland) e regras
  explícitas para o agente (não instalar o que existe, `sudo` do dono, não reiniciar
  a sessão). Descoberta que destravou: **Ubuntu 24.04 também tem Regolith 3.5**
  (`noble v3.5`) e o 3.4→3.5 é **troca de componente** no repo, não reinstalação.
  Notificações ganharam seção própria (dunst × xfce4-notifyd + verificação) e o
  browser virou **decisão por máquina**, com detecção em vez de `apt install`
  cego — foi o que o agente da máquina do trabalho tropeçou.

- **Valores por máquina fora do repo (2026-12-12)**: o Xresources do Regolith é
  pré-processado com `cpp` e o `-I` aponta para `~/.config/regolith3/Xresources.d`.
  O dotfiles termina com `#if __has_include("machine")` + `#include "machine"`, então
  cada máquina tem o seu `Xresources.d/machine` (no `.gitignore`): browser
  (`wm.program.browser`), nome da bateria (`battery.name`) e limite
  (`battery.low-at`). Sem o arquivo, nada acontece. O `primary_battery` do polybar
  passou a ler `${xrdb:battery.name:BAT0}`.

- **Pré-voo da máquina do trabalho (2026-12-12)**: Ubuntu **24.04.5 (noble)**,
  amd64, sessão atual **GNOME/Wayland** (Regolith ainda não logado). Regolith
  **3.4** instalado (desktop 4.10.0, repo `noble v3.4`, i3 **4.23**; `regolith-x11.desktop`
  presente). Browser: **google-chrome-stable (deb)** + firefox, **sem chromium** —
  exatamente o caso do `wm.program.browser` por máquina. `BAT0`, interfaces
  `wlp0s20f3`/`enp0s31f6`, FiraMono Nerd presente. Faltam: `xfce4-notifyd`,
  `flameshot`, `iw`, `mosquitto_sub`. Dois furos no runbook que isso expôs: (a) no
  **3.4** quem disputa o nome de notificação é o **rofication**, e a sessão o executa
  direto (`82_rofication-ilia` → `$wm.program.notifications`), o que vence a ativação
  D-Bus — o override sozinho não bastava; (b) **`iw`** faltava na lista de pacotes
  (é o clique do Wi-Fi). De quebra, o `wm.program.notifications` esbarrou na macro
  `linux` do cpp (`x86_64-1-gnu`) — resolvido com `#undef linux`. Decisão: **subir
  para 3.5** (o 3.5 existe para noble e o repo é só trocar o componente), o que
  também elimina o rofication.

- **Include por máquina sem depender da sessão**: a `session-common` do 3.4 é 1.2.0
  e pode não passar o `-I` para `Xresources.d` (aqui, 1.3.1, passa). O include virou
  **relativo ao próprio Xresources** (`#include "Xresources.d/machine"`): o cpp
  sempre procura no diretório do arquivo que inclui, então funciona nas duas versões.

- **Simulação do 3.5 na máquina do trabalho (2026-12-12)**: o agente montou o
  índice do `noble v3.5` num diretório temporário (sem sudo) e simulou. Resultado:
  **162 upgrades, 16 novos, 0 remoções** — 43 upgrades de `regolith-*` (desktop
  4.11.0, wm 4.13.1, session 1.3.1), 12 novos (dependências: `i3xrocks-*`,
  `regolith-i3-next-workspace`, `unclutter-xfixes`, `slop`) e 119 fora do
  Regolith (segurança do Ubuntu: xserver, systemd, mesa, gnome-shell…). O
  `regolith-unclutter-xfixes` é **upgraded**, não removido; o `remontoire` nem
  está instalado. O `i3-wm` **fica em 4.23** (vem do Ubuntu, não do Regolith) —
  o 4.25.1 é só no 26.04; nada do dotfiles usa recurso do 4.25.

- **Correção no doc (2026-12-12)**: eu tinha escrito que "no 3.5 a chave
  `wm.program.notifications` é ignorada". **Errado**: o partial
  `82_rofication-ilia` existe no pacote `regolith-wm-rofication-ilia` do **3.5
  também** (4.13.1, resolute e noble — confirmado baixando o .deb) e a sessão
  executa `$wm.program.notifications` direto. A razão de aqui o D-Bus decidir é
  que **este pacote não está instalado nesta máquina** (é *Recommends* de
  `regolith-wm-config`/`session-flashback`); na máquina do trabalho ele veio do
  3.4 e continua. A chave é o que redireciona — necessária onde o partial existe.

- **Upgrade 3.5 da máquina do trabalho em andamento (2026-12-12)**: o agente
  leu o doc novo, concordou com as correções e está rodando o `full-upgrade`
  (demora). Ordem confirmada: componente → `apt update` → `full-upgrade` →
  remover `regolith-i3-i3xrocks` → `regolith-look-dracula` + `xfce4-notifyd`/
  `flameshot`/`iw` → `dotbot`. O logout/reboot é do Dalton. Depois: validar no
  X11, criar o `Xresources.d/machine` (`wm.program.browser: google-chrome-stable`)
  e rodar o checklist do §10.

- **Módulo de atualizações na barra (2026-12-12)**: `module/apt-updates`
  (custom/script, condicional) mostra `📦 <n>` e `󰋘` quando há reboot pendente;
  clique → `module-detail.sh updates` com acionáveis × disponíveis/faseados,
  idade do cache e reboot. Conta o que o `apt upgrade` instalaria (`Inst`), não
  o `apt list --upgradable`: este inclui os adiados por **faseamento**
  ("deferred due to phasing"), que o apt segura por dias — foi o "17 parado"
  depois de um `apt upgrade`. Ícones: `fa-cube` (U+F1B2, cubo sólido) e
  `cod-debug_restart` (U+EAD2), com o reboot **antes** da contagem
  (`caixa reboot n`). O `fa-box` virava lixeira a 11px e o `cod-package` era
  wireframe.
  Validado capturando a **janela da polybar** direto (`import -window`), porque a
  tela estava bloqueada e o screenshot do root mostrava só o locker.

- **BUG (2026-12-12, reportado pelo Dalton):** o status de pacotes a atualizar
  **voltou a mostrar `17`** em vez de `0`. É o mesmo número dos 17 *phased* de
  antes — investigar se o script voltou a contar `apt list --upgradable` (que
  inclui os faseados), se pegou cache velho ou se esses 17 continuam retidos por
  faseamento depois de um novo `apt upgrade`. Comparar
  `apt-get -s upgrade | grep -c '^Inst'` × `apt list --upgradable` e revisar
  `i3/polybar/config` (`module/apt-updates`) + `module-detail.sh updates`.
  **Deixado para depois, a pedido do Dalton.**

- **BUG (2026-12-13, reportado pelo Dalton): o power menu não funciona** — nenhuma
  das 5 opções (`super+p`, `i3/polybar/scripts/powermenu/main.sh`) faz nada.
  Hipóteses (não investigadas ainda, só registradas):
  1. **Lock/Sleep**: o `lock.sh` chama **`betterlockscreen`**, que **não está
     instalado** nesta máquina (`command -v` vazio). Sleep = `lock.sh` +
     `systemctl suspend`, então falha junto (não haveria o que bloquear).
  2. **Shutdown/Restart/Logout**: `main.sh` usa `ans=$(confirm_exit &)` — com o `&`
     dentro da substituição de comando o `ans` volta **vazio na hora**, nunca casa
     `yes/y`, e cai no `msg` ("Available Options - yes / no / n"). É o formato
     original do autor do menu; no i3 antigo talvez ninguém tenha notado.
  3. Ainda não verificado se o `rofi` abre (tema `.rasi`) — `rofi` está instalado.
  **Também pendente de decisão:** o Dalton quer **tirar algumas opções** do menu
  (quais? provável Sleep, pelo lock quebrado — **confirmar**). Mexer em `main.sh`
  (confirm + remoção de itens), possivelmente trocar o lock por outra ferramenta.
  **Deixado para depois, a pedido do Dalton.**

- **Containers e Bambu detalhada (2026-12-12)**: `module/containers`
  (condicional, `interval = 30`) mostra o logo do runtime (`dev-docker`/`dev-podman`)
  + contagem; clique lista nome (imagem). Sem docker nesta máquina — testado com
  um `docker` falso no PATH e a polybar subida com esse PATH; o clique funciona
  (a posição do módulo **anda** com o texto da impressora/CPU, o que enganou o
  teste: usei `format-background` vermelho para achar o bloco).
  `module-detail.sh bambu` abre MQTT por 4 s, pede `pushall` e mostra peça,
  estado, %, camadas, tempo, bico/mesa (°C arredondados) e AMS (deduplicado,
  sem o `-1%` de "desconhecido"). Testado ao vivo: "Reindeer_130%_scale_0.20(2)",
  60%, 488/876, 1h14, 220/220 °C, 55/55 °C, PLA.

- **Internet "de verdade" na barra (2026-12-12)**: `module/internet`
  (condicional, `interval = 60`) checa gateway (ping), DNS (`getent`) e HTTP 204
  (`connectivitycheck.gstatic.com`); aparece só quando alguma camada falha, com
  `fa-cloud` (U+F0C2) na cor normal e **underline** vermelha. O clique diz qual
  camada caiu. O `format = %{O-8}<label>` compensa o bearing do glifo (tinta
  ~2,5 px à direita no avanço): sem ele o vão esquerdo fica maior que o direito e
  a linha parece descentralizada; com -8 dá margens 1/1 e vãos 12/11.
  Motivo: o ícone do Wi-Fi só mostra o link — não pega portal cativo/DNS fora.
  Testado com fakes no PATH (gateway sem rota e `curl` falhando) e a polybar
  real; no normal fica invisível.

- **Ideia registrada (2026-12-12)**: menu genérico estilo rofi (filtro + submenus)
  para mudar configurações — em `memory/personal/ideias/menu-config-generico-rofi.md`,
  para conversar depois.

- **Reload empilhava barras de novo (2026-12-12)**: ao rodar vários reloads
  seguidos, apareceram 7 polybars (y=898..1054). Causa: a polybar demora
  **segundos** para sair no TERM (espera os módulos `tail`), e o script
  desistia no loop de 5 s e subia outra. Correção: matar **antes** os módulos
  longos (`battery-health.sh`, `bambu-status.sh`, `split-status.sh`), esperar
  até 15 s e `pkill -9` se ainda houver. Verificado com 3 reloads seguidos e 2
  simultâneos: sempre 1 barra.

- **Latência TCP na barra (2026-12-12)**: `module/ping` (fixo, `interval = 10`)
  mostra só o número (`14ms`, sem ícone) — `time_connect` do curl na 443. Sem
  ICMP de propósito (firewall corporativo bloqueia ping). Fica **à direita do
  `wireless-network` com o mesmo `format-background`** (leem como um status só;
  a listra segue no `cpu` sem recolorir). O `format = %{O-6}<label>` encosta o
  número no wifi **sem remover o padding dele**; o vão fica sem clique e as
  regiões não se sobrepõem (testado: ícone → Wi-Fi, número → Ping). Alvo por
  máquina via `ping.tcp.host`/`ping.tcp.port` (default
  `connectivitycheck.gstatic.com:443`). Clique → 3 amostras com mín/méd/máx;
  falha de connect mostra `—` (o módulo não some). Formato: até 1 s em ms
  (`999ms`); acima disso trunca para segundos inteiros com `+` (`4.6s` →
  `+4s`); o
  `--connect-timeout 5` estourado vira `+5s`; falha que não é timeout vira `—`.
  O cartão do clique para na primeira falha (não multiplica 5 s por 3).

### 5ª rodada (2026-12-13: a nuvem do `internet` que não sai da barra)

- **BUG (reportado pelo Dalton):** o módulo `internet` mostrava a nuvem (`fa-cloud`) com a
  linha vermelha mesmo com a internet boa — e o clique respondia
  "Gateway OK, DNS OK, HTTP OK". Ou seja: o script estava certo, quem mentia era a barra.
- **Causa (polybar 3.7.2):** o `custom/script` só troca o label quando consegue **ler uma
  linha** do stdout — em `src/adapters/script_runner.cpp` (`run()`) o `set_output()` fica
  dentro de `if (poll_read(fd, 250) && !got_output)`. Script que sai **sem imprimir nada**
  nunca chama `set_output`, então o label anterior **fica**. E o módulo só se esconde quando
  `output.empty() && exit_status == 0` (`src/modules/script.cpp`, `get_output()`), o que
  nunca acontece porque o output velho continua lá. Resultado: no dia em que uma camada
  caiu (no boot, antes do DHCP), a nuvem entrou na barra e **nunca mais saiu** — nas
  execuções seguintes o script terminava ok **sem imprimir nada**.
- **Prova em bancada** (barra de teste isolada, `override-redirect`, config em
  `/tmp/opencode/polybar-probe/`, fora do repo): script que imprime `CLOUD` com um flag e,
  sem o flag, ou imprime uma linha vazia (`printf '\n'`) ou não imprime nada.
  A) com flag → `CLOUD`; B) flag removido, modo "sai calado" → **`CLOUD` fica** (bug
  reproduzido); C) flag removido, modo `printf '\n'` → **label limpo, módulo some**. Não
  foi preciso mexer no config do dotfiles para provar.
- **Correção** em `i3/polybar/scripts/internet-status.sh`: o caminho de sucesso termina com
  `printf '\n'` e o porquê está no cabeçalho do script. De quebra o comentário do ícone foi
  corrigido (dizia `cod-globe U+EB01`; o código usa `fa-cloud U+F0C2`). Testado no script:
  sucesso → `\n`; `curl` falso com rc≠0 → `icone` + `\n`. Depois do reload a nuvem sumiu.
- **Mesmo defeito latente, já corrigido (2026-12-13)**: `apt-updates.sh` (sem pendências e
  sem reboot) e `containers-status.sh` (`[ n -gt 0 ] && printf` / `exit 0` sem runtime)
  saíam calados e ficariam presos no dia em que aparecessem pela primeira vez. Os dois
  agora terminam em `printf '\n'` (o `containers` também no ramo "sem runtime"), com o
  porquê comentado. Testado: `containers` sem docker → `\n`; `apt-updates` com `apt-get`
  falso vazio e sem reboot → `\n`; só com reboot pendente → ícone + `REBOOT`. Já fazem
  certo desde antes: `spacex-next-launch.sh` e `status-gpg-key-expire.sh` (`echo ""`) e
  `bambu-status.sh` (`printf '%s\n'` com texto vazio).
  **Receita: imprimir linha vazia, nunca "nada".**
- **`apt-updates`: os 17 são reais (análise de 2026-12-13)** — não é label velho:
  `apt-get -s upgrade` fecha em **17 upgraded, 0 not upgraded**, `grep -c '^Inst '` = 17 e
  `apt list --upgradable` = 17. Não há **faseamento** nenhum hoje (`apt-cache show` dos 17
  não traz `Phased-Update-Percentage`; `apt-config dump` não tem chave de fase) — então o
  `apt upgrade` instalaria os 17 agora. O lote é **outro** que o do upgrade de
  2026-12-12 17:34 (que instalou 26 pacotes, `apt upgrade` do Dalton): agora são
  `gpg`/`gnupg` 2.4.8-4ubuntu3.**2** (correção do `gpg --verify` com armadura sem CRC24,
  LP #2173093, upload de 06/11), `ldap` 2.6.10 → 2.6.13 e `gnome-session` .1 → .2, todos
  vindos de **`resolute-updates`**. O que explica o "voltou a 17": o módulo lê o **cache
  local**, que só muda no `apt update` (o `apt-daily` trouxe este lote na coleta de
  **2026-12-13 03:16** — os arquivos de `resolute-updates` em `/var/lib/apt/lists` têm
  essa data; a coleta anterior era 12/12 16:59). Ou seja: 0 → 17 por atualizações novas,
  com o mesmo número por coincidência — não número congelado. E a partir de agora um
  "caiu para 0" **limpa** a barra, porque o script imprime linha vazia.
- **`apt upgrade` feito pelo Dalton (2026-12-13):** 0 pacotes pendentes, e a barra **limpou**
  o `📦 17` depois do reload — prova de ponta a ponta do fix (antes ele ficaria preso).
  **Pegadinha do `interval = 1800`**: o módulo só reavalia a cada 30 min, então logo depois
  do upgrade ele ainda mostra a contagem velha por até meia hora (foi o que aconteceu
  aqui); o reload do `i3-polybar-reload.sh` resolve na hora. A contagem agora é 0 `Inst`.

- **Pedido de 2026-12-13 (para depois): módulo de incidente do GitHub Status**
  (`module/github-status` + `scripts/github-status.sh`): condicional, só aparece com
  incidente aberto, com o ícone do GitHub e **linha vermelha em baixo**
  (`format-underline = ${colors.alert}`); o **clique mostra a URL do incidente**.
  - **Fonte:** `https://www.githubstatus.com/api/v2/status.json` (`indicator`:
    `none|minor|major|critical`) e `.../api/v2/incidents/unresolved.json` (nome/`shortlink`
    do incidente) — público, sem token. `interval` ~300 s e `curl --max-time` 3.
  - **A pergunta do Dalton — o balão renderiza link clicável? SIM, verificado hoje:** o
    `xfce4-notifyd` anuncia a capability **`body-hyperlinks`** (`GetCapabilities` via
    `dbus-send`) e um corpo com `<a href="https://www.githubstatus.com/">…</a>` sai
    **azul e sublinhado** (capturado da janela da notificação). Ou seja: dá para clicar no
    cartão e ir direto ao incidente. O clique em si (abrir o browser) não foi testado.
  - **Regras do gênero aprendidas:** imprimir **linha vazia** quando não há incidente
    (polybar não limpa label sozinha — ver o bug acima); o glifo do GitHub precisa existir
    na `FiraMono Nerd Font` (conferir com `convert -font` antes, como na 3ª rodada); o
    `click-left` aponta para um `case` novo em `module-detail.sh`.

### 6ª rodada (2026-12-13: power menu reescrito — só Logout/Restart/Shutdown)

- **Pedido do Dalton:** ficar só com **Logout, Restart e Shutdown** e, se valesse,
  reescrever/mover o script. Decisão: reescrito e movido.
- **Onde mora agora:** `i3/scripts/powermenu.sh`, junto dos outros scripts do i3 — power
  menu é ação do WM, não módulo da polybar. Saiu o diretório
  `i3/polybar/scripts/powermenu/` inteiro (o `main.sh` do adi1090x + `powermenu.rasi`,
  `confirm.rasi`, `message.rasi`, `styles.rasi`, `colors.rasi`, `launcher.rasi`,
  `networkmenu.rasi`).
- **Tema:** nenhum novo. Usa o `~/.i3/rofi/dialogs/listpick.rasi` (o mesmo de `super+r` /
  `super+e`), então o menu já nasce na paleta do dotfiles — o tema do adi1090x era um
  **segundo** conjunto de cores, fora da paleta (era o que motivava a nota "Cores do
  Xresources nos pickers do rofi" no runbook, que foi atualizada).
- **Sem campo de digitação, com uptime no topo (pedido do Dalton, 2026-12-13):** o
  `inputbar` passou a ter **só o `prompt`** — `-theme-str 'inputbar { children: [ prompt ];
  } prompt { expand: true; }'` — e o prompt mostra **`Uptime: <uptime -p sem o "up ">`**
  (`-p "Uptime: $uptime"`). Resultado: a caixa de texto do menu virou uma linha de status
  e sobram só as 3 opções. Sem `entry` não há filtro; a navegação é a do próprio rofi —
  **Ctrl+p/Ctrl+n** e as setas (conferido com `xdotool`: `Return` → logout, `ctrl+n` →
  restart, `ctrl+n ctrl+n` → shutdown, `ctrl+p` do topo cicla para o shutdown, `Escape` →
  nada). **Pegadinha:** `-kb-row-up`/`-kb-row-down` **não existem** na linha de comando do
  rofi 2.0.0 (sai com **rc 65 e nenhuma mensagem**); Ctrl+k/Ctrl+j também não são binding
  desta versão. Não precisa mexer: os defaults cobrem Ctrl+p/Ctrl+n.
- **Sem confirmação:** escolher já executa, o Escape é a saída. A confirmação do menu
  antigo era `ans=$(confirm_exit &)` — o `&` dentro da substituição de comando fazia o
  `ans` voltar **vazio**, nada casava `yes/y` e **toda** opção caía no `msg` "Available
  Options - yes / no / n". Somado ao `betterlockscreen` ausente, era o "nenhuma opção
  funciona" de 2026-12-13.
- **Ações:** Logout → `i3-msg exit`; Restart → `systemctl reboot`; Shutdown →
  `systemctl poweroff`. `POWERMENU_DRY_RUN=1` imprime o comando em vez de executar (é o
  que permite testar sem desligar a máquina).
- **Glifos** (FiraMono Nerd Font, na mesma faixa da barra): `fa-sign_out` U+F08B,
  `fa-refresh` U+F021 e `fa-power_off` U+F011 (o mesmo do `[module/power]`).
- **Testes:** dry-run com `xdotool` sobre o menu aberto — `Return` → `i3-msg exit`,
  `Down Return` → `systemctl reboot`, `Down Down Return` → `systemctl poweroff`,
  `Escape` → nada; `Down×3` cicla e volta ao Logout (o `listpick.rasi` tem
  `cycle: true`). Ponta a ponta: `i3-msg reload` + `xdotool key super+p` com
  `i3-msg -t subscribe -m '["binding"]'` mostrando
  `exec --no-startup-id ~/.i3/scripts/powermenu.sh`; e o **clique no ícone de power da
  barra** também abriu o menu. Captura da janela conferida: 3 itens com ícone, paleta do
  dotfiles.
- **Call sites:** `i3/regolith/i3/config.d/80_keybindings.conf` (`$mod+p`) e
  `i3/polybar/config` (`[module/power]` → `click-left`).
- **Sobra:** o `i3/scripts/lock.sh` foi **removido** (2026-12-13) — chamava
  `betterlockscreen`, que não está instalado, e o `Super+Esc` do Regolith já trava a tela
  (confirmado pelo Dalton).

### 7ª rodada (2026-12-13: módulo do GitHub Status)

- **Pedido:** status de incidente do GitHub na barra, ícone do GitHub com linha vermelha
  embaixo, clique mostrando a URL do incidente.
- **`i3/polybar/scripts/github-status.sh`** (novo): `interval = 60`, condicional. Lê
  `githubstatus.com/api/v2/status.json` e compara `status.indicator` (`none`/`minor`/
  `major`/`critical`). Saída:
  - incidente (`indicator != none`) → octocat `fa-github` (**U+F09B**) com **linha
    vermelha** (`polybar.alert`);
  - incidente **resolvido nos últimos 5 min** → o mesmo octocat com **linha verde**
    (`polybar.ok`, via `format-fail`), a pedido do Dalton: é janela de sinalização, não
    estado;
  - nada a mostrar → **linha vazia** (módulo escondido);
  - API fora do ar / `jq` falhando → linha vazia e o **estado não é tocado** (erro de
    rede não é incidente do GitHub — quem avisa disso é o `internet`).
  Estado entre execuções em `$XDG_RUNTIME_DIR/github-status.state` (`<estado> <epoch>`):
  o primeiro "não há mais" depois de `active` grava `resolved <epoch>`, e é esse carimbo
  que conta a janela de 5 min (não a contagem de execuções).
- **Glifo — e um bug meu de parsing:** eu li o `post` do RobotoMono Nerd Font errado. Na
  versão 2 da tabela o `glyphNameIndex` guarda um **índice de nome** (0 = `.notdef`,
  `>= 258` = posição na lista de strings **menos 258**); eu tratei como índice direto,
  então tudo saiu deslocado em 258 nomes — o "octocat" que escolhi (`U+F28F`) era outra
  coisa (o Dalton reconheceu a cara do FreeBSD na barra). Corrigido o parser, os nomes
  batem com a expectativa (`fa-github` U+F09B, `dev-github_badge` U+E709,
  `oct-mark_github` U+F408) e o glifo passou a ser **`fa-github` U+F09B** — o octocat
  em círculo, que é o que se lê bem a 11px. **Lição:** desconfie do resultado e olhe o
  render; e leia a spec do `post` antes, não depois.
- **Link:** o payload do incidente **não** traz `url`; só `shortlink` (**`stspg.io`**, o
  encurtador do Statuspage — não é encurtamento nosso). A URL canônica é montada com o
  `id` do incidente: `https://www.githubstatus.com/incidents/<id>` (conferido 200 com um
  incidente antigo).
- **Clique:** `module-detail.sh github-status` (id 5012) — mostra a descrição do
  indicador e **um bloco por incidente com só o título** + o link canônico
  (`githubstatus.com/incidents/<id>`) como `<a href>` clicável. O status interno
  (`investigating`) e o "desde <data>" saíram a pedido do Dalton: o cartão é atalho para
  abrir o incidente, não o relatório dele.
- **Cor dinâmica da underline (2ª tentativa, a que ficou):** a primeira ideia foi tag
  no label (`%{+u}%{u#cor}ICONE%{-u}`), mas a underline do **texto** cobre só o avanço do
  glifo — metade do bloco (o Dalton viu na barra: "a linha só vai até a metade"). A do
  **módulo** cobre o bloco inteiro, como na bateria. Como `format-underline` é estático
  por módulo, a solução é o **`format-fail`** do `custom/script`: o script sai **0** com
  incidente (usa `format`, vermelho = `${colors.alert}`) e sai **1** quando o incidente
  acabou de resolver (usa `format-fail`, verde = `${colors.ok}`), com
  `format-fail-padding = 1` e `label-fail = %output%` para o bloco ficar idêntico.
  **Consequência a lembrar: sair ≠ 0 aqui significa "resolvido", não erro.** Um módulo
  só, sem `%{+u}` e sem cor vindo do `xrdb` (as cores voltaram a ser do config).
  Medido: linha de **21 px** nos dois estados (antes eram 9 px), igual à largura do
  bloco. O `notificar()` ganhou um 5º argumento opcional
  de TTL (20 s aqui, contra 10 s do padrão) porque o cartão tem link para ler e clicar.
  Sem incidente → "Tudo operacional: <descrição>"; API muda → aviso de "sem resposta".
  **Confirmado na tela:** o `xfce4-notifyd` renderiza o link azul/sublinhado.
  (`jq` por índice, um incidente por vez — evita depender de IFS/delimitador.)
- **Barra:** `[module/github-status]` em `i3/polybar/config`, logo depois do `internet`
  (os dois são alerta): `format = %{O-6}<label>`, `format-padding = 1`,
  `format-underline = ${colors.alert}` e `click-left` para o detalhe; entrou em
  `modules-right` entre `internet` e `gpg-key-status`.
- **Pegadinha nova (importante):** a underline só aparece porque o `[bar/base]` tem
  **`underline-size = 2`**. Na barra de probe (sem essa chave) o `format-underline` não
  desenha **nada** — nem no `custom/text` de controle. Perdi um tempo achando que era o
  glifo.
- **Testes:** script com a API real → `\n`; `curl` falso com `indicator=minor` → octocat;
  `none` → `\n`; `curl` com rc≠0 → `\n`; detalhe em `DETAIL_DRY=1` nos três casos (2
  incidentes, sem incidente, API fora); notificação real capturada da janela; módulo
  renderizado numa polybar de probe (`env-PATH`/`env-GH_FAKE` para injetar o falso) com
  a underline visível; barra real recarregada e o módulo escondido (status `none`).
- **Teste do estado (2026-12-13)** com `XDG_RUNTIME_DIR` e `curl` falsos: frio+`none` →
  vazio/`none`; `active` → vermelho/`active`; resolveu agora → verde/`resolved`; 100 s
  depois → verde; 301 s depois → vazio/`none`; API falhando com estado `active` → vazio e
  **estado intacto**. As duas cores conferidas na polybar de probe (mesma espessura).
- **Simulação na barra de verdade (2026-12-13, a pedido do Dalton):** o
  `[module/github-status]` do config foi apontado (temporariamente) para wrappers em
  `/tmp/opencode/sim/` que rodam os scripts **reais** contra uma API falsa (`curl` no
  `PATH`) com um incidente **antigo de verdade** (`Disruption with GitHub Actions`,
  2026-12-07, id `53t083fsgv4t`): o octocat apareceu com a underline vermelha na posição
  real e o clique abriu o cartão com o link canônico. Depois o config voltou do backup e
  a barra foi recarregada (nenhum caminho de simulação ficou). **Cuidado:** com o Dalton
  usando a máquina, `xdotool mousemove` + `click` na barra **não** é confiável (o mouse
  físico ganha) — para testar o handler, chame o script direto.

### 8ª rodada (2026-12-14: instalação do 3.5 fechada na máquina do trabalho)

Máquina do trabalho (Ubuntu **24.04.5 noble**, Intel Arrow Lake-U,
sessão GNOME/Wayland): a ordem 1–5 do §3.2 do runbook foi executada e verificada.

- **Upgrade 3.4 → 3.5 (2026-12-14)**: componente trocado no repo (`noble v3.4` →
  `v3.5`) + `apt update`, e o `full-upgrade` rodou com **`--no-remove`** — o gatilho
  do §3.2 ("pare e pergunte se sair algo fora do Regolith") virou **trava**, não
  recomendação. Resultado **idêntico à simulação**: 168 upgrades, 16 novos,
  **0 remoções**, 1 faseado (`tmux`, sem `apt-mark hold`). `REGOLITH_VERSION=3.5`,
  `regolith-desktop 4.11.0`, `session-flashback 1.3.1`, `wm-config 4.13.1`,
  `i3-wm` segue **4.23** (vem do Ubuntu). Sem erro e sem conffile conflitante.
- **Passos 3–5**: `regolith-i3-i3xrocks` removido (1 pacote, 22,5 kB — e o upgrade
  o havia subido para 4.13.1, confirmando que a remoção tem de vir **depois**);
  `regolith-look-dracula 0.11.0` + `xfce4-notifyd 0.9.4` + `flameshot 12.1.0` +
  `iw 6.7` instalados (**9 novos, 0 remoções**); `dotbot` criou os 3 links novos
  (`~/.local/share/dbus-1/services/org.freedesktop.Notifications.service`,
  `~/.themes/xfce4-notifyd` e `~/.config/autostart/solaar.desktop`).
- **`Xresources.d/machine` daquela máquina**: criado com
  `wm.program.browser: google-chrome-stable` (não há chromium lá — o caso que o
  §3.5 previu). É o **mesmo arquivo** pelos dois caminhos (`~/.config/regolith3` é
  symlink para o dotfiles) e o `git check-ignore` confirma que segue fora do repo.
- **Verificações fora da sessão**: com o wrapper do 3.5
  (`/usr/lib/regolith/regolith-xres-cpp`, que **só existe a partir do 3.5** — no 3.4
  a sessão carrega com `xrdb -I … -merge`), o `wm.program.browser` sai `chromium` e
  depois `google-chrome-stable` (o último vence); o `wm.program.notifications` sai
  certo; o include **relativo** resolve **através do symlink** (testado em sandbox,
  espelhando o caminho real); e o alvo do override de D-Bus existe. O wrapper do 3.5
  só faz `exec cpp -fno-extended-identifiers`, **sem** `-undef` — logo o
  `#undef linux` é mesmo necessário.
- **Falcon (CrowdStrike) com a unit em `failed`**: o `needrestart` do upgrade tentou
  reiniciar o `falcon-sensor` e falhou com **`219/CGROUP`** — o processo antigo (do
  boot) segura o cgroup, então a nova instância não sobe. **O sensor está rodando**
  (`falcond` PID 1171 desde 02/dez); limpa num reboot, que também aplica o
  `systemd`/X/gnome-shell que o upgrade subiu. Nada foi tocado no agente (corporativo).
- **Pendente naquela máquina**: logout → sessão **Regolith / X11** e o checklist do
  §10. Na sessão: `busctl … GetServerInformation` deve responder **`xfce4-notifyd`**
  (não `rofication`), `xrescat wm.program.browser` = `google-chrome-stable`,
  `pgrep -cx polybar` = 1 e `xfconf-query -c xfce4-notifyd -p /theme -s xfce4-notifyd`.
- **Nomes de BT por máquina — decisão tomada (2026-12-14; implementado no mesmo dia,
  ver "Decisões" abaixo)**: o §8.2 manda ajustar os nomes no `i3/polybar/config`, que
  é **versionado** — contraria a regra do próprio §8.1 (valor de máquina fora do repo).
  **Correção de premissa (2026-12-14, depois da conferência):** eu tinha escrito que
  "os BT do config são de outra máquina" — **errado**. A máquina do trabalho tem os
  **mesmos três aparelhos** (`bluetoothctl devices`: `EDIFIER WH950NB`, `AnnePro2`,
  `MX Master 3S`) e os padrões versionados (`TUNE|EDIFIER`, `MX`, `AnnePro2`) **sempre
  casaram com eles**. O `hidpp_battery_*` que me confundiu é a entrada HID++/UPower do
  **mesmo** MX Master 3S (o `serial` dela é o MAC do Bluetooth), não de outro aparelho.
  A mudança por máquina continua certa como **generalização** — e a cadeia de bateria
  dispensa o solaar —, mas **não** estava consertando defeito nenhum nesta máquina.
  A conferência está no bullet "A máquina do trabalho — conferida", abaixo.
  **Decisão do Dalton:** os nomes vão para o **Xresources** (o `Xresources.d/machine`,
  não versionado), com **env como override** — o "pro env também" que ele pediu. O
  Xresources é o lar certo porque é o mesmo tipo de valor do `battery.name`
  (`i3/polybar/config:3`, `=${xrdb:battery.name:BAT0}`), que já mora lá; env precisaria
  de uma fonte nova para um valor que é **preferência**, não **detecção** — as três
  únicas envs de hoje (`PRIMARY_DISPLAY`, `WIFI_INTERFACE`, `WIRED_INTERFACE`) saem do
  `i3-polybar-reload.sh:29,41,42`, todas detectadas.
  **A pegadinha (provada em 2026-12-14 numa barra de probe isolada)**: a polybar 3.7.1
  **não expande `${env:…}` *nem* `${xrdb:…}` dentro do `exec`** — os dois chegam
  literais no shell e quebram a linha (`sh: 1: Bad substitution`; o runbook só
  registrava o caso do `xrdb`, que foi o que motivou o `xrescat` na paleta). Então o
  valor **não pode vir da linha do `exec`**: quem lê é o **script**, no idioma que já
  existe em `tcp-ping.sh:12`
  (`${PING_TCP_HOST:-$(xrescat ping.tcp.host connectivitycheck.gstatic.com)}` — env
  primeiro, Xresources como fallback).
  **Desenho proposto:** (1) o `bt-device-status.sh` passa a receber o **papel**
  (`headset`/`mouse`/`keyboard`) como 1º arg e resolve o nome por
  `${BT_HEADSET:-$(xrescat bt.headset "TUNE|EDIFIER")}` (idem mouse/teclado) — o
  default fica **no script**, como o `ping.tcp.host`, então a máquina de referência não
  muda; o parser já tem um `device-name` **comentado** (`:85`) como gancho; (2) os 3
  `exec` do `i3/polybar/config` (`:327`, `:335`, `:343`) passam a só o papel; (3) o
  `Xresources.d/machine` da máquina que diferir recebe `bt.headset`/`bt.mouse`/
  `bt.keyboard` — a do trabalho ganharia os dela, ou nada se aceitar os módulos vazios.
  Relacionado: o `is_logitech_mouse()` (`:70`) casa `M720|MX` no **alias** do
  dispositivo — é heurística de suporte ao solaar, não o nome configurável.
  Pela convenção do plano, isto entra **aqui primeiro** e só depois é refletido no
  runbook (§8.2 e a nota do §8.1). **Implementação feita em 2026-12-14 e validada localmente — ver abaixo (sem commit, aguardando review).**

- **Validação do desenho (2026-12-14) — é um bom caminho, com ajustes:**
  - **O padrão env→`xrescat` está certo** (o mesmo de `tcp-ping.sh:12`) e foi
    testado: com `BT_HEADSET` setado o `xrescat` nem roda (`${VAR:-$(…)}` é
    preguiçoso no bash) e, sem a chave, o `xrescat` devolve o default inteiro (o `|`
    passa). **Com `DISPLAY` ausente o `xrescat` falha** (rc 255, stdout vazio), então
    o script **precisa de guarda**: papel desconhecido ou nome resolvido vazio →
    linha vazia (hoje `grep -E ""` casaria **todos** os devices) e `2>/dev/null` para
    não sujar o log com `Can't open display`.
  - **"Módulo vazio" não existe hoje:** o ramo `else` (`bt-device-status.sh:63`)
    imprime `ICON_NOT_PAIRED` quando o nome não casa nenhum device (testado com nome
    inexistente → `OFF`). Só `bluetooth.service` inativo é que não imprime nada — e aí
    **sem `\n`**, o que deixa o label preso (o mesmo defeito dos módulos
    condicionais da 5ª rodada). Na máquina do trabalho, se os 3 devices não estiverem
    lá, os 3 módulos mostrariam o ícone de "desconectado". **Decisão do Dalton:**
    aceitar o ícone apagado (sem sentinela para esconder módulo) e explicar no clique
    — ver "Decisões" abaixo; corrigir o ramo do serviço inativo com `printf '\n'`.
  - **A máquina do trabalho — conferida (2026-12-14):** o `bluetoothctl devices` de lá
    dá `EDIFIER WH950NB` / `AnnePro2` / `MX Master 3S`, e os **três casam com os
    defaults** (`TUNE|EDIFIER`/`MX`/`AnnePro2`) → **nada a preencher** em `bt.*`. O
    mouse **está** no BlueZ (MAC `D2:64:...`), não é receptor: o
    `hidpp_battery_*` é a entrada HID++/UPower do **mesmo** aparelho (o `serial` dela é
    o MAC do BT), e é isso que faz o casamento do UPower por `serial` funcionar. Rodando
    o script novo lá: `headset` → ícone cortado (pareado, **não** conectado), `mouse` →
    `90%` e `keyboard` → `100%`; o cartão do clique (`DETAIL_DRY=1`) diz
    `MX Master 3S · 90% (input-mouse)` / `Bateria: 90% · descarregando (BlueZ)`. O ramo
    do serviço inativo imprime `\n` (conferido com `systemctl` falso). O
    `is_logitech_mouse()` (`:70`) era heurística fixa `M720|MX` no alias — os nomes por
    papel **não** mudam a leitura de bateria. **(Depois decidido substituir a heurística
    por uma cadeia genérica — ver "Decisões" abaixo.)**
  - **Miudezas:** (a) o `grep -E` de hoje casa a **linha inteira** do
    `bluetoothctl devices` (inclusive o MAC — um padrão que seja só hex, tipo `ED`,
    casaria endereço; melhor casar só o alias); (b) padrão que casa 2 devices deixa
    `device_paired` com 2 MACs e o `bluetoothctl info` responde `not available`
    (testado) — `head -1` ou preferir o conectado; (c) manter o papel como 1º arg
    via `case` (defaults nos ícones seguem 2º–4º); (d) atualizar o bloco de exemplo
    do `Xresources` (`machine` com `bt.*`), §8.1/§8.2 e a linha de troubleshooting
    de BT no runbook.
  - **Testes mínimos da implementação:** os 3 defaults reproduzem a saída de hoje
    nos devices atuais (`EDIFIER WH950NB`/`AnnePro2`/`MX Master 3S`); `BT_MOUSE=…`
    vence o `xrescat`; `bt.mouse` no `xrdb` vence o default; papel desconhecido,
    nome vazio e serviço inativo → linha vazia.

- **Decisões do Dalton e desenho final (2026-12-14, implementado e validado no mesmo dia):**
  - **Device não encontrado = ícone cortado** (`ICON_NOT_PAIRED`), sem sentinela para
    esconder módulo; o **clique** é que explica o estado.
  - **Clique nos 3 módulos**: `click-left` em cada módulo →
    `module-detail.sh bt <papel>` (IDs 5013 headset / 5014 mouse / 5015 keyboard).
    Cartões:
    - **não encontrado**: o padrão que tentou casar, **a origem** (env
      `BT_<PAPEL>`, chave `bt.<papel>` do `xrdb` ou default do script), aviso de
      `bluetooth.service` inativo / falha do `xrescat` quando for o caso, e a lista
      de **devices conhecidos** do `bluetoothctl devices` (ajuda a escolher o valor
      do `bt.*` na máquina nova);
    - **encontrado, desconectado**: nome/MAC, "pareado, não conectado", padrão + origem
      e bateria só se houver leitura;
    - **conectado**: nome/alias (se diferir), MAC, bateria + estado
      (carregando/descarregando/cheia) e a **fonte** da leitura; ícone do cartão pelo
      `Icon:` do `bluetoothctl info` (`audio-headset`/`input-mouse`/`input-keyboard`,
      fallback `bluetooth`); incluir outros campos úteis se existirem (ex. `RSSI`).
  - **Um script só, ícones por módulo**: o `bt-device-status.sh` continua recebendo
    os ícones de cada módulo (2º–4º args); o **papel** (1º arg) só resolve o padrão.
    `ICON_PAIRED`/`ICON_NOT_PAIRED` escolhem pelo `Connected:` do
    `bluetoothctl info`, e o glifo de carregando (4º arg) vale para qualquer papel
    que o passe (hoje só o mouse).
  - **Bateria — cadeia genérica, sem nome de aparelho fixo** (substitui o
    `is_logitech_mouse()` `M720|MX`): cada fonte é lida **para o MAC/alias casado**, e
    a primeira que responder vence (a fonte vai no cartão):
    1. **BlueZ** — `bluetoothctl info <MAC>` → `Battery Percentage` (ao vivo; deu
       **100%** no AnnePro2 e **90%** no MX Master 3S aqui);
    2. **UPower** — casa por `serial` = MAC (case-insensitive) ou `native-path`
       `.../dev_XX_XX_...`; dá `percentage` + `state`. Aqui:
       `battery_hidpp_battery_8` (model `MX Master 3S`, serial `d2:64:...`, 90%
       discharging) e `keyboard_dev_80_F5_...` (AnnePro2, 100%). É o que cobre a
       entrada `hidpp_battery_*` (o **mesmo** mouse, casada pelo `serial` = MAC do BT)
       sem solaar — conferido também na máquina do trabalho
       (`battery_hidpp_battery_53`, `serial d2:64:...`); o `state` do UPower
       passa a decidir o glifo de carregando (não só o solaar);
    3. **solaar** — só último recurso e **por nome**: `solaar show "<alias>"` (aceita
       substring; ~6 s aqui, então só roda se 1 e 2 não derem percentual), parse
       `Battery:`/`BatteryStatus.*`;
    4. **pactl** — **sair** o grep global `grep -i battery | head -1` (pega a
       primeira bateria de qualquer sink e mente); se um headset precisar, só com
       casamento pelo nome, depois de testar com ele conectado.
  - **Implementação**: biblioteca compartilhada `bt-lib.sh` (resolução
    papel→padrão+origem, casamento por alias, leitura da bateria) usada pelo
    `bt-device-status.sh` e pelo `module-detail.sh`, para barra e cartão não
    divergirem. `grep` só no **alias** (não na linha inteira/MAC); se casar mais de
    um, preferir o `Connected: yes` (senão o primeiro). Guarda de papel/nome vazio →
    linha vazia; `printf '\n'` no serviço inativo. Atualizar o exemplo do
    `Xresources` (`machine` com `bt.*`), o §8.1/§8.2 e a linha de troubleshooting de
    BT no runbook.

- **Implementação e validação (2026-12-14):**
  - **`i3/polybar/scripts/bt-lib.sh`** (novo, POSIX sh): `bt_resolve` (papel →
    padrão + origem: `BT_*` > `xrescat bt.<papel>` > default; distingue chave
    ausente rc=1 de falha do `xrescat` rc≠0, cai no default e guarda o aviso);
    `bt_lookup` (casa **só no Alias** com `grep -Eq`, prefere conectado, senão o
    primeiro; ignora linha sem `Alias`); `bt_battery` (BlueZ → UPower por
    `serial`/`native-path` → solaar por nome, guardando pct/estado/fonte/
    carregando) e `bt_known_names`.
  - **`bt-device-status.sh`**: 1º arg = papel, ícones 2º–4º preservados; sem
    `is_logitech_mouse()` e sem o `pactl` global; papel inválido, padrão vazio ou
    `bluetooth.service` inativo → `printf '\n'`; device ausente/desconectado →
    `ICON_NOT_PAIRED`; conectado → `ICON_PAIRED` + carregando + `%`.
  - **`module-detail.sh bt <papel>`** (IDs 5013/5014/5015): cartões de não
    encontrado (padrão, origem, aviso de xrescat, devices conhecidos),
    desconectado (nome/MAC, padrão/origem, bateria se houver), conectado
    (nome/alias, MAC, bateria + estado + fonte, RSSI se houver) e serviço
    inativo/papel inválido; ícone pelo `Icon:` do `bluetoothctl info`.
  - **Config/Xresources/runbook**: os 3 `exec` passam só o papel; `click-left` em
    cada módulo; exemplo de `bt.headset/bt.mouse/bt.keyboard` no bloco do
    `machine` do `Xresources`; §8.1/§8.2/troubleshooting atualizados.
  - **Testes reais (sem mexer nos devices)**: headset `OFF` (desconectado),
    mouse `ON 90%`, teclado `ON 100%` — mesmos valores de antes; os 3 cartões em
    `DETAIL_DRY=1` (conectado com bateria/estado/fonte, desconectado com
    padrão); barra recarregada (`pgrep -cx polybar` = 1).
  - **Testes com fakes** (`bluetoothctl`/`upower`/`solaar`/`xrescat`/`systemctl`
    no PATH): papel desconhecido e serviço inativo → linha vazia; padrão só hex
    (`ED`) não casa MAC; sem match/desconectado → `OFF`; BlueZ 80% + UPower
    `charging` → `ON CHG 80%`; BlueZ sem bateria + UPower 42% (por `serial`) e
    43% (por `native-path`) → `ON 42%/43%`; só solaar 77% `CHARGING` → `ON CHG
    77%`; env vence `xrescat`; `xrescat` rc=255 cai no default com aviso no
    cartão; 2 matches prefere o conectado; cartões de não encontrado (lista os
    conhecidos), desconectado, serviço inativo e papel desconhecido. **Nenhum
    device foi desconectado/conectado.**
  - **Falta**: só o **clique real** na sessão X11. (Comitado e empurrado em
    `67226ae`..`12e73c7`; a conferência dos devices na máquina do trabalho foi
    **feita** — os três casam com os defaults, nada a preencher em `bt.*`.)

### 9ª rodada (2026-12-14: o picom e a config que não é lida)

Conversa sobre o compositor e o rofi. **Descoberta a confirmar** — lida no código,
**não** validada numa sessão Regolith (a máquina está em Wayland; ver p-13). O
Dalton vai conferir.

- **O que é o picom:** compositor para X11 (o fork vivo do `compton`):
  redireciona cada janela para um buffer fora da tela, monta a imagem final e só
  então a desenha — todo o resto é efeito que **só existe por causa disso**. No
  `picom/picom.conf`: composição (`backend = "glx"`), opacidade
  (`inactive-opacity`/`active-opacity`/`frame-opacity`, `detect-client-opacity`,
  `wintypes.*.opacity`), dim da janela inativa (`inactive-dim` +
  `inactive-dim-fixed`), sombras (`shadow*` + `shadow-exclude`), fade (`fading`,
  `fade-*`, `fade-exclude`), blur (`blur-background`, comentado), **saber quem
  está em foco** (`mark-wmwin-focused`, `mark-ovredir-focused`,
  `use-ewmh-active-win`, `detect-transient`, `detect-client-leader`) — sem isso
  não existe "janela inativa" —, VSync (`vsync`, `xrender-sync-fence`) e
  performance (`unredir-if-possible`, `use-damage`, `glx-no-rebind-pixmap`).
- **"Bordas arredondadas" não são do picom.** Ele só **detecta** cantos
  arredondados (`detect-rounded-corners`) e trata a janela como retangular na hora
  de desenhar a **sombra** (`shadow-ignore-shaped`). Quem arredonda é o **tema**
  (no rofi, o `border-radius` do `i3/rofi/dialogs/listpick.rasi`). O
  `corner-radius` nativo só veio no picom **12**; aqui é o **11.2.4**.
- **A descoberta: o `picom.conf` do dotfiles não está na cadeia do Regolith 3.5.**
  O `picom_config()` de `/usr/share/regolith-compositor/init` resolve assim: 1º
  `$HOME/.config/regolith3/picom/config` (se existir); senão
  `xrescat regolith.compositor.picom.config /etc/regolith/picom/config` — e o
  init **sempre** chama `picom --config "$config"`. Conferido nesta máquina:
  `~/.config/regolith3/picom/config` **não existe**, a chave
  `regolith.compositor.picom.config` **não está setada em nenhum arquivo** (nem
  `i3/regolith/Xresources`, nem `Xresources.d/machine`, nem `/etc/regolith/`) e o
  `xrescat …` devolve **`/etc/regolith/picom/config`**. O
  `~/.config/picom/picom.conf` (o link do dotbot, `install.conf.yaml:11-12`) só
  seria lido se o picom fosse chamado **sem** `--config`.
  → **Valem os valores do `/etc`, não os do dotfiles.** **(Corrigido na sessão —
  ver 10ª rodada: nem o dotfiles, nem o `/etc`; vale o `picom.conf` do *look*,
  `/usr/share/regolith-look/dracula/picom.conf`.)**
- **Diferenças que isso implica** (dotfiles × `/etc` efetivo):

  | chave | dotfiles | `/etc` (efetivo) |
  | --- | --- | --- |
  | `inactive-opacity` | 0.9 | 1 |
  | `active-opacity` | 0.95 | 1 |
  | `frame-opacity` | 0.95 | 1 |
  | `inactive-dim` | 0.3 | 0.03 |
  | `fade-delta` | 4 | 3 |
  | sombra entre monitores | `xinerama-shadow-crop` | `crop-shadow-to-monitor` |
  | `dock` | shadow + `opacity 0.85` | só shadow |

  O `/etc` é **mais novo**: já usa `crop-shadow-to-monitor` e traz o ajuste dos
  especificadores `@:c`/`@:32a` para o picom 11. O do dotfiles ainda tem
  `xinerama-shadow-crop`, que o picom 11 avisa ser deprecado — confirmado com
  `picom --config picom/picom.conf --diagnostics` (o config **parseia**, com o
  warning; `Accelerated: 1`).
- **Se a decisão for usar os valores do dotfiles**, o caminho é um destes:
  **(a)** linkar o config em `~/.config/regolith3/picom/config` (1º da cadeia; o
  `regolith3/` é justamente o dir de override do Regolith); **(b)** setar
  `regolith.compositor.picom.config` no `Xresources.d/machine`; **(c)** **adotar o
  `/etc`** e remover o `picom/` do dotfiles (hoje config morta).
- **Rofi (gancho):** o `listpick.rasi` usa `transparency: "real"`, que **só
  funciona com compositor** — é o picom que dá a transparência real do rofi.
- **A confirmar depois (o Dalton vai conferir):** tudo acima. Na sessão X11,
  `pgrep -a picom` mostra o `--config` realmente usado.

### 10ª rodada (2026-12-14: o laço da sessão X11 na máquina do trabalho)

Primeira entrada na sessão Regolith/X11 na **máquina do trabalho** (24.04). A
sessão **não fica de pé**: entra em laço.

- **Sintoma:** a polybar some inteira e reaparece; o i3 reinicia a cada ~6s.
- **Causa (medida):** `regolith-x11.service` em laço de ~6,4s — **88 reinícios**
  contados (`NRestarts`). O ciclo, no journal: `Started regolith-x11.service` →
  ~0,9s depois `State 'stop-sigterm' timed out. Killing.` → `Main process exited,
  code=killed, status=9/KILL` → `Failed with result 'timeout'` → `Scheduled
  restart job, restart counter is at N`. Cada volta **derruba o cgroup da sessão**
  (i3, polybar, picom, `i3-swap-focus`, `nm-applet`, `xfce4-notifyd`…) e sobe tudo
  de novo. **A polybar é vítima, não causa.**
- **Descartado, com evidência:** o **dotfiles** (nada nele para/reinicia a sessão
  — `grep systemctl` só acha `reboot`/`poweroff` no `powermenu.sh`); o
  `regolith-x11.target` e o `gnome-session-initialized.target` (grep exato no
  journal do ciclo: **0 ocorrências**); o `Xresources`/cpp (falhava, mas a saída
  saía **completa** e o script seguia até "launching i3"); e o `systemctl`
  (monitor do D-Bus da sessão por 11s: só `SetEnvironment` do i3, **nenhum
  `StopUnit`**).
- **Não determinado (aberto):** **quem** pede o teardown. Não existe a linha
  "Stopping regolith-x11.service", não há `StopUnit` no bus, as dependências não
  ciclam e a unit tem `RefuseManualStop=on` (stop manual é recusado).
- **Agravante conhecido:** os módulos de longa duração da polybar (`tail = true`:
  `battery-health`, `bambu-status`, `split-status`) seguram o shutdown por vários
  segundos — e o `TimeoutStopSec` da unit é **5s**. É por isso que **todo** ciclo
  termina em SIGKILL em vez de sair limpo (o próprio `i3-polybar-reload.sh`
  documenta esse hold de 5s).
- **Contexto que importa:** a máquina **não reinicia desde 2026-12-02**, e o
  upgrade de 14/dez trocou **`systemd` (255.4-1ubuntu8.18 → .19),
  `xserver-xorg-core` (2:21.1.12-1ubuntu1.6 → .9), `mutter`/`libmutter-14-0` e
  `libsystemd0`**. O PID 1 e o kernel em execução são de antes do upgrade; os
  pacotes, de depois.
- **Decisão:** **reboot** — passo mais barato que limpa estado ruim de sessão e,
  de quebra, resolve a unit `failed` do `falcon-sensor` (`219/CGROUP`). O journal
  deste boot fica em `journalctl -b -1`.
- **Se o laço voltar depois do reboot:** não é estado sujo — é a maquinaria de
  sessão do **3.5 no noble** (`regolith-session-flashback` 1.3.1 com
  **gnome-session 46**; a própria unit cita 48/49). **Plano B:** voltar o
  componente do repo para **`noble v3.4`**.
- **Correção da 9ª rodada — o picom de verdade:** `pgrep -a picom` na sessão dá
  `picom --config /usr/share/regolith-look/dracula/picom.conf`. Ou seja: **nem o
  `~/.config/picom/picom.conf` do dotfiles, nem o `/etc`** — vale o picom.conf do
  **look**, porque é o look que seta `regolith.compositor.picom.config`. As duas
  hipóteses da 9ª rodada estavam erradas.
- **Defeito achado no dotfiles (independente do laço):** o `Xresources` usava `#`
  como comentário em 5 linhas (`:8`, `:9`, `:13`, `:15`, `:17`); comentário de
  Xresources é `!`. O cpp do 3.5 (`regolith-xres-cpp`) lê `#` como diretiva e
  falhava (`rc=1`) 5× por start de sessão — inofensivo (as linhas eram
  descartadas como comentário, que era a intenção), mas errado e ruidoso.
  **Corrigido para `!` nesta sessão** (working tree): o cpp passou a sair `rc=0`
  sem erro.
- **Resultado do reboot (mesmo dia):** o laço **voltou idêntico** — 60 restarts e
  então `Failed with result 'start-limit-hit'` → `OnFailure` →
  `regolith-x11-failed.service` → **`gnome-session-failed.service`** (a tela
  "GNOME Session Failed") → `gnome-session-shutdown.target` → **a sessão cai** (é
  por isso que se volta ao GDM). O laço **não é infinito**: para no
  `StartLimitBurst=3`/`StartLimitIntervalSec=15s`.
- **O `Xresources` está exonerado:** com a correção do `!`, os erros de cpp foram a
  **0** neste boot — e o laço continuou igual.
- **GNOME/X11 é estável nesta máquina:** sessão `ubuntu:GNOME` em x11, `gnome-shell`
  com PID fixo, **zero** ocorrências de `stop-sigterm`/`Scheduled restart`/
  `regolith-x11` desde o login. Ou seja: **o X11 e o gnome-session daqui estão
  sãos** — o problema é a maquinaria de sessão do **Regolith 3.5 no noble**.
- **Agente corporativo exonerado:** o `dcuserservice.service` (ManageEngine UEMS)
  reinicia na sessão **GNOME também** (`Failed with result 'signal'`, 2×) e o GNOME
  segue estável → não é ele.
- **Hipótese forte da causa (a confirmar):** o
  `/usr/share/gnome-session/sessions/regolith-x11.session` declara
  `RequiredComponents=…;gnome-flashback;regolith-x11;` — e `regolith-x11` resolve
  para a unit `regolith-x11.service`, que tem **`Restart=always` +
  `RestartMode=direct`**. No GNOME, componente obrigatório que sai **encerra a
  sessão**; com `Restart=always`, o serviço ressuscita e a sessão é encerrada de
  novo → **laço**. Casa com os fatos: o stop **sem** linha "Stopping
  regolith-x11.service" (quem derruba é o gnome-session, pelo alvo), o
  `dcuserservice` reiniciando **uma vez só** (no primeiro encerramento) e a sessão
  **subir bem** antes de morrer (`gnome-session-initialized.target` + "Entering
  running state"). Agrava: as units do 3.5 foram escritas para **gnome-session
  48/49** e o noble tem **46** (`46.0-1ubuntu4`).
- **Testes combinados (2026-12-14):** (a) sessão **`i3` puro** (`Exec=i3`, usa o
  `/etc/i3/config` — sem gnome-session nem Regolith) e **`i3-with-shmlog`** (aí o
  `i3-dump-log` funciona), para isolar "o X11+i3 funcionam aqui?"; (b) **drop-in
  `Restart=no`** em `~/.config/systemd/user/regolith-x11.service.d/restart.conf` —
  se a sessão ficar de pé com isso, o tropeço inicial era pontual e o
  `Restart=always` era o motor do laço.
- **Drop-in aplicado (2026-12-14):**
  `~/.config/systemd/user/regolith-x11.service.d/restart.conf` com
  `[Service] Restart=no` — conferido em `systemctl --user show
  regolith-x11.service -p Restart` (era `always`) e em `systemctl --user cat`.
  Reverter: `rm -rf ~/.config/systemd/user/regolith-x11.service.d/ && systemctl
  --user daemon-reload`. O `RestartMode=direct` e o
  `OnFailure=regolith-x11-failed.service` continuam como estão.
- **Mecanismo do stop — achado em 2026-12-14, com o journal de UM ciclo:** o
  `gnome-session-monitor.service` roda `/usr/libexec/gnome-session-ctl --monitor`,
  que **cria `$XDG_RUNTIME_DIR/gnome-session-leader-fifo`** e, nas palavras das
  próprias strings do binário, *"Start gnome-session-shutdown.target when receiving
  EOF or a single byte on stdin"*. Esse alvo **conflita** com o da sessão
  (`Conflicts=gnome-session-shutdown.target` no `gnome-session-x11@.target`) → é
  **ele** que derruba a sessão, e é por isso que **não existe** a linha "Stopping
  regolith-x11.service". Na tentativa das 20:10: o FIFO teve escritor por ~2,3s (o
  "session leader") e depois deu EOF → shutdown. Ou seja: **o líder da sessão está
  saindo ~2,3s depois de a sessão ficar pronta** (a sessão chega a
  `gnome-session-x11-services-ready.target` + "Entering running state" antes).
- **Com `Restart=no` o laço morre** (0 restarts): a sessão cai **uma vez** e volta
  ao GDM. Isso **refuta** a parte "tropeço pontual" da hipótese: o shutdown é real
  e recorrente — o `Restart=always` só o transformava em laço.
- **`--builtin` NÃO é saída:** o gnome-session 46 não tem a opção (o `--help` lista
  só `--systemd-service`, `--autostart`, `--session`, `--debug`, `--failsafe`) — o
  caminho não-systemd que o próprio Regolith usa em jammy/bookworm não existe aqui.

### 11ª rodada (2026-12-14: plano B — downgrade para o `noble v3.4`)

Depois de a 10ª rodada provar que o X11, o i3 e o gnome-session estão sãos e que o
problema é a camada de sessão do 3.5, fomos para o plano B.

- **O repo tem o v3.4 para noble** — o `Release` do suite `noble` lista
  `Components: main v3.2 v3.3 v3.4 v3.5`.
- **Fonte trocada** em `/etc/apt/sources.list.d/regolith.list` (`noble v3.5` →
  `noble v3.4`), com backup em `regolith.list.v35.bak`.
- **Downgrade determinístico**: 56 pares `pacote=versão` tirados do `Packages` do
  v3.4 (nada de resolver escolhendo por conta), com `--allow-downgrades`. A
  **simulação** deu: `0 upgraded, 3 newly installed, 53 downgraded, 1 to remove and
  31 not upgraded`.
- **A única remoção** (`unclutter-xfixes`, do Ubuntu) é legítima e checada: o
  `regolith-unclutter-xfixes` do v3.5 faz `Depends: unclutter-xfixes (>= 1.5)`,
  enquanto o do v3.4 faz `Replaces/Provides/Conflicts: unclutter-xfixes` — o pacote
  antigo **embute** o seu próprio. Os 3 "newly installed" são temas de ícone do
  Ubuntu que a build antiga puxa (`gnome-icon-theme`, `faba-icon-theme`,
  `moka-icon-theme`).
- **Versões antes → depois**: `regolith-session-flashback` 1.3.1 →
  **1.2.0-1ubuntu1**; `regolith-session-common` 1.3.1 → **1.2.0-1ubuntu1**;
  `regolith-desktop` 4.11.0 → 4.10.0; `regolith-compositor-picom-glx` 1.4.1-1 →
  1.4.0-1; `i3xrocks` (+11 módulos) 6.0.1 → 5.5.3; `ilia` 0.20.1 → 0.18.1;
  `regolith-look-dracula` 0.11.0 → 0.9.3. Instalado sem erro, e **nenhum conffile do
  Regolith estava modificado** localmente (`dpkg -V` limpo).
- **O v3.4 tem a MESMA arquitetura de sessão**: a unit `regolith-x11.service` segue
  `Type=notify` + `Restart=always` + `PartOf/BindsTo=regolith-x11.target`, e o
  `regolith-x11.session` segue com
  `RequiredComponents=…;gnome-flashback;regolith-x11;`. As diferenças que o 3.5
  acrescentou são o **`RestartMode=direct`** e o **`regolith-x11-failed.service`**
  (o v3.4 usa `OnFailure=gnome-session-failed.target` direto). → **o teste na
  sessão é que decide.**
- **Restos do 3.5 que sujariam o experimento** (arquivos de config do i3 cujos
  donos só existem no 3.5 — e a config do v3.4 inclui esses diretórios com `*`, logo
  executaria helpers do 3.5): `i3/config.d/40_workspace-memory`
  (`regolith-i3-workspace-memory`), `i3/config.d/61_touchpad_gestures`
  (`regolith-i3-touchpad-gestures`), `i3/config.d/80_wallpaper_folder`
  (`regolith-i3-wallpaper-folder`) e `common/config.d/65_quick_toggles`
  (`regolith-wm-quick-toggles`). Os **5 pacotes órfãos** (`+regolith-wallpaper-cycle`)
  foram **removidos cirurgicamente** (`apt-get remove --purge` dos 5; simulado: só
  `Purg`, **sem cascata**). O dotfiles **não** referencia nenhum deles (checado).
- **NUNCA rodar `apt autoremove` nesta máquina**: a simulação mostrou que ele levaria
  `i3xrocks` + módulos, `dracula-icon-theme`, `slop`/`libslopy`, `libglew2.2`,
  `libluajit-5.1-2`, `libfwupd2`, `bridge-utils` e `ubuntu-fan`.
- **Rollback** (volta ao 3.5): primeiro
  `sudo cp /etc/apt/sources.list.d/regolith.list.v35.bak /etc/apt/sources.list.d/regolith.list`
  e depois `sudo apt-get update && sudo apt-get install $(dpkg -l | awk '/regolith/{print $2}')`
  — com a fonte em v3.5 o candidato fica maior que o instalado, então é um upgrade
  normal.
- **Estado ao fim da rodada**: fonte = `noble v3.4`, drop-in `Restart=no` no lugar, e
  o teste da sessão Regolith/X11 é o próximo passo.
- **Resultado do teste (2026-12-14): o v3.4 FALHA IGUAL.** 0 restarts (o drop-in
  `Restart=no` segura o laço) e uma queda só: `Started` 20:31:44 → stop ~20:31:45.7 →
  SIGKILL 20:31:50 → `Failed with result 'timeout'` → sessão encerrada. Ou seja: **a
  versão do Regolith não é a variável** — a hipótese "3.5-on-noble quebrado" está
  **refutada**, e o plano B se esgotou.
- **Mecanismo refinado (v3.4):** o **líder** da sessão (o `gnome-session-binary
  --session=regolith-x11` lançado pelo GDM) **vai embora ~1,2s depois de "Entering
  running state"**; o FIFO do líder dá EOF; o `gnome-session-ctl --monitor` dispara o
  `gnome-session-shutdown.target`; e o `gnome-session.target` fica **inactive** às
  `20:31:45.712` — o mesmo instante em que o stop do serviço começa. Numa sessão **sã**
  (GNOME) o `lsof` confirma o desenho: **escritor do FIFO =
  `gnome-session-binary --session=ubuntu`** (o líder) e **leitor =
  `gnome-session-ctl --monitor`**. Ou seja: o líder **sobrevive** no GNOME e **sai** no
  Regolith.
- **Workaround testado (2026-12-14):** `systemctl --user mask
  gnome-session-monitor.service` (symlink em `~/.config/systemd/user/` → `/dev/null`;
  `is-enabled` = `masked`). Vale a partir do **próximo** start de sessão — o manager da
  sessão atual segue com a instância antiga (`Watching session leader`). A ideia: se é
  o monitor que transforma a saída do líder em desmonte, a sessão sobrevive, porque o
  i3/polybar são geridos pelo systemd e **não dependem do líder**. Reverter:
  `systemctl --user unmask gnome-session-monitor.service`. O drop-in `Restart=no`
  **fica** como segunda rede.
- **Pendências desta linha de investigação:** (b) voltar para `noble v3.5` (o 3.4 não
  comprou nada; o 3.5 é o da máquina de referência) e (c) reportar no upstream — o
  repro é forte e **independente da versão** (3.4 e 3.5 caem igual em
  noble/gnome-session 46, com GNOME e i3 puro sãos).
- **O teste do mask foi INVALIDADO por um resto (2026-12-14):** o monitor da sessão
  GNOME anterior (**PID 85473**) **continuou vivo** depois de a sessão GNOME acabar — e
  o **FIFO é por usuário** (`$XDG_RUNTIME_DIR/gnome-session-leader-fifo`, compartilhado
  entre sessões; o arquivo sobrevive, e o mtime dele mudou para 20:38 na tentativa). O
  journal entregou: `gnome-session-monitor.service: Got notification message from PID
  85473, but reception is disabled.` → **mascarar a unit não mata a instância já em
  execução**, e é ela que segue lendo o FIFO e disparando o `gnome-session-shutdown.target`
  na sessão nova. **Reteste limpo:** nenhum monitor vivo (conferido com `lsof`: ninguém
  segurava o FIFO), o FIFO velho removido e a unit mascarada.
- **Descartado:** o `--disable-acceleration-check` **existe** no `gnome-session-binary`
  (as `strings` mostram "Disable hardware acceleration check" e o nome da opção) — não
  é opção inválida.
- **Reteste limpo do mask: TAMBÉM CAIU (2026-12-14, 20:41:58).** Sem monitor vivo,
  FIFO velho removido e a unit mascarada, a sessão morreu igual — 0 restarts (o drop-in
  segura) e queda ~2s depois de subir. **Diferença importante:** desta vez **não** houve
  `Reached target gnome-session-shutdown.target` antes da queda; o que aparece é
  `20:42:00.261 gnome-session.target - GNOME Session is inactive.` — **sem nenhuma linha
  "Stopping"**. Ou seja: o **monitor está exonerado** (e o FIFO também, como gatilho
  único) — o encerramento vem do nível do **gnome-session** (o gerente/líder da sessão),
  e não de um `systemctl` nem de um alvo de shutdown explícito.
- **Exonerados até aqui (todos com evidência):** a versão do Regolith (3.4 = 3.5), o
  `Xresources`/cpp, o agente corporativo (ManageEngine), o `--disable-acceleration-check`,
  o monitor/FIFO do líder, e o próprio X11/i3/gnome-session (GNOME/X11 e i3 puro são
  estáveis nesta máquina).
- **O que sobra:** o **líder/gerente da sessão** (`gnome-session-binary`) encerrando a
  sessão ~2s depois de ela ficar pronta, só na sessão Regolith. Próximo instrumento
  possível: rodar a sessão com **`--debug`** — o `regolith-session-x11-launch` repassa
  `"$@"` ao `gnome-session`, então um entry de sessão próprio em
  `/usr/local/share/xsessions/` (com `Exec=/usr/bin/regolith-session-x11-launch --debug`)
  faria o gnome-session dizer **por que** encerra (a saída cai no journal).
- **Instrumento de debug instalado (2026-12-14)** para o próximo teste: o entry de
  sessão `/usr/local/share/xsessions/regolith-x11-debug.desktop` chama o wrapper
  `/usr/local/bin/regolith-x11-debug`, que roda a sessão com `--debug` e manda a saída
  para `~/regolith-debug/regolith-session-debug.log` (log estável, fora do `/tmp` —
  p-14). As **fontes ficam versionadas com o plano**:
  `plans/projeto/regolith-i3-no-ubuntu/regolith-x11-debug.desktop` e
  `plans/projeto/regolith-i3-no-ubuntu/regolith-x11-debug.sh`. (`/usr/local/bin` não
  existia nesta máquina; foi criado.)
- **Rascunho da issue upstream guardado, NÃO postado (a pedido):**
  `plans/projeto/regolith-i3-no-ubuntu/issue-upstream-x11-session.md` — repo alvo
  `regolith-linux/regolith-desktop` (conferido: nenhuma das 27 abertas cobre), com a
  nota de sanitização (sem hostname, MAC, nomes de terceiros ou empresa).
- **O `--debug` não entregou a razão (2026-12-14, 20:49 e 20:53):** a saída do
  `gnome-session-binary` (o líder) tem **7 linhas** e para — `Enabling debugging`,
  `hardware acceleration check is disabled` e 4× `GLib-GIO-DEBUG: Using
  cross-namespace EXTERNAL authentication`. **Nenhum erro, nenhum componente saindo.**
  E como o wrapper ficou esperando o filho e a linha do `rc=` **nunca apareceu**, o
  líder **não saiu: ele trava/para de logar**. Isso **refuta** a hipótese "o líder sai
  e o DM encerra a sessão" — o wrapper manteve o processo da sessão vivo e a sessão
  caiu igual.
- **Pista concreta que sobrou (o FIFO):** abrir um FIFO para **escrita** bloqueia até
  haver um **leitor**, e o leitor é o `gnome-session-ctl --monitor`. No journal, o
  `gnome-session-monitor.service` **sobe na sessão GNOME** (20:32:16) e **não aparece
  subindo** nas tentativas do Regolith depois disso — e o FIFO
  (`/run/user/1001/gnome-session-leader-fifo`, por usuário) existe com **ninguém
  segurando**. Hipótese: o líder fica **bloqueado no `open(FIFO, O_WRONLY)`**.
  **Confundimento a lembrar:** o mask aplicado às 20:36 garante que o leitor **nunca**
  sobe, então as tentativas 20:41/20:49/20:53 não servem para julgar isso; as tentativas
  **sem** mask (20:10, 20:31) caíam igual, com o monitor presente.
- **Placar final da investigação:** a sessão Regolith/X11 cai ~2s depois de ficar pronta
  em **todas** as configurações tentadas (3.4 e 3.5; monitor mascarado e não; sem resto
  de pacote; FIFO removido; com `--debug`), sempre com o `gnome-session.target` ficando
  **inactive sem stop job**. O que resta exige instrumentação mais funda (`strace` no
  líder) ou a visão de quem mantém o gnome-session.
- **CAUSA RAIZ ACHADA (2026-12-14, 20:58, com `strace` no líder):** o líder **trava no
  `open()` do FIFO**:

  ```
  20:58:32.975973 mknodat(AT_FDCWD, "/run/user/1001/gnome-session-leader-fifo", S_IFIFO|0666) = -1 EEXIST (File exists)
  20:58:32.976086 openat(AT_FDCWD, "/run/user/1001/gnome-session-leader-fifo", O_WRONLY|O_CLOEXEC) = ? ERESTARTSYS
  20:58:42.610953 --- SIGHUP {si_signo=SIGHUP, si_code=SI_KERNEL} ---
  20:58:42.614466 +++ killed by SIGHUP +++
  ```

  Abrir um FIFO para **escrita** bloqueia até haver um **leitor** — e o leitor
  (`gnome-session-ctl --monitor`, via `gnome-session-monitor.service`) **não sobe na
  sessão Regolith**: nenhuma linha "Starting gnome-session-monitor" naquela sessão,
  **mesmo com a unit desmascarada**. O líder fica **10s bloqueado** e morre por
  **SIGHUP** → a sessão cai. (O FIFO é **por usuário** e o **líder** é quem o cria —
  o `mknodat` deu `EEXIST` porque o arquivo da sessão anterior persistiu.)
  - **Deadlock provável (hipótese):** o gerente da sessão só sobe o monitor **depois**
    de o líder se declarar pronto, e o líder não chega lá porque está bloqueado no
    FIFO. Na sessão **GNOME** funciona — provavelmente porque um monitor de uma sessão
    anterior segue vivo e segura o FIFO para leitura (é a explicação que casa com o
    `gnome-session-monitor` da GNOME **nunca** ter parado no journal depois de 20:32).
  - **Workaround candidato:** garantir um **leitor permanente** no FIFO. Como um
    serviço *de usuário* morre com a sessão (e perde a corrida), o candidato é um
    serviço **de sistema** que abra o FIFO para leitura e o mantenha aberto.
- **CAUSA RAIZ FINAL (2026-12-14, ~21:15): o problema NÃO é o Regolith — é o dotfiles.**
  Com os parciais do i3 do dotfiles **escondidos** (o symlink `~/.config/regolith3/i3`
  movido para `i3.disabled`, e um diretório vazio no lugar), a sessão **Regolith/X11
  FICOU DE PÉ**: `XDG_SESSION_DESKTOP=regolith-x11`, `i3 -c /etc/regolith/i3/config`
  estável, `regolith-x11.service` com **`NRestarts=0`** e **zero laços**. Ou seja: **a
  config de fábrica do Regolith funciona no noble** — o que quebrava era a config do i3
  do dotfiles (um dos 5 parciais: `80_keybindings`, `81_notifications`,
  `85_battery_alert`, `99_polybar`, `99_window`).
  - **O mecanismo:** quem encerra é o **GDM** — o `sighup-watch` (bpftrace) pegou
    `gdm-session-worker` mandando **SIGHUP para PID negativo** (o grupo de processos da
    sessão). E o `Xorg.0.log` mostrava o **re-probe de EDID/RandR** como última coisa
    antes de o X morrer — e quem chama `xrandr` é o `i3-polybar-reload.sh` do dotfiles
    (`export PRIMARY_DISPLAY=$(xrandr -q | grep conn | grep primary ...)`), que **só**
    roda na sessão Regolith. **Suspeito nº 1: `99_polybar.conf`.**
  - **Instrumentos (transitórios; fontes versionadas com o plano):** `sighup-watch`
    (bpftrace — nomeia quem manda SIGHUP; foi o que pegou o `gdm-session-worker`) e
    `session-monitor` (D-Bus login1/systemd1). Fontes em
    `plans/projeto/regolith-i3-no-ubuntu/{sighup-watch.sh,session-monitor.sh}`.
  - **A issue upstream (c) está CANCELADA** — não é bug do Regolith; bom que ficou
    guardada. O rascunho fica como registro histórico em
    `plans/projeto/regolith-i3-no-ubuntu/issue-upstream-x11-session.md`.
  - **Próximo passo:** bisectar os 5 parciais **na própria sessão viva** (reabilitar um
    de cada vez e rodar `i3-msg reload`), e então corrigir o arquivo culpado.
- **A CAUSA É A POLYBAR SUBINDO NO LOGIN (2026-12-14, ~21:37) — bissecção fechada:**
  - `99_polybar.conf` habilitado + login limpo → **cai**;
  - o `i3-polybar-reload.sh` rodado **na mão** (sessão já assentada) → **sobe a barra e
    NÃO cai**;
  - parcial com **só** `exec_always --no-startup-id xrandr -q` → **não cai** (o X
    sobrevive ao re-probe; a assinatura de EDID aparece no `Xorg.0.log` e o log
    continua depois dela);
  - parcial com **só** `exec_always --no-startup-id polybar --reload … main` → **cai**.
  → **Subir a polybar ~1s depois do login derruba o servidor X**, e o GDM então encerra
  a sessão (`gdm-session-worker` → SIGHUP no grupo). Os outros 4 parciais são **inertes**
  (só `bindsym`/regras, 0 execs).
- **Correção aplicada no dotfiles (working tree, SEM commit — p-01):** guarda no topo do
  `i3/scripts/i3-polybar-reload.sh` — espera até 30 s o servidor X ter **10 s de vida**
  antes de mexer na barra (`_x_uptime()` = `ps -o etimes= -p "$(pgrep -x Xorg | head -1)"`).
  É **workaround**: o fundo é um bug do X/driver (a polybar subindo nessa janela); o
  `xrandr`/`PRIMARY_DISPLAY` **continua necessário** (o monitor primário desta máquina é
  o `HDMI-1`, não o `eDP-1` do default do polybar config).
- **Instrumentos a desmontar quando fechar:** `sudo systemctl stop sighup-watch
  session-monitor`; o entry de debug (`/usr/local/share/xsessions/regolith-x11-debug.desktop`
  + `/usr/local/bin/regolith-x11-debug`) e a fonte dos dois ficam em
  `plans/projeto/regolith-i3-no-ubuntu/`.

### 12ª rodada (2026-12-14, ~21:40: a guarda de 10 s não bastou; o X não morre)

Medido na máquina do trabalho (boot 0), com todos os 5 parciais do dotfiles de volta:

- **A guarda de 10 s entrou e não resolveu** — o login caiu igual. **Mas a guarda não é
  confiável:** ela mede `pgrep -x Xorg | head -1`, e esse `Xorg` pode ser de outro escopo
  (ex.: o do greeter) — aí o uptime volta grande e ela **não espera nada**. Trocada pelo
  **uptime do i3** (`pgrep -x i3`, 1 por sessão, inequívoco) com limiar generoso (60 s) e
  **log de diagnóstico** em `~/regolith-debug/polybar-reload.log`.
- **O servidor X NÃO morre.** Na queda das 21:40, a sessão viveu de `21:40:03` a ~`21:40:14`;
  o X **seguiu logando** (re-probes de EDID às `21:40:06` e `21:40:14`) e só terminou às
  `21:40:23` (`Server terminated successfully (0)`) — **depois** do SIGKILL do systemd. Quem
  encerra é o **GDM, por fora**: `gdm-session-worker` → SIGHUP no grupo, **sem rastro no
  journal** entre `21:40:07` e `21:40:19` e **sem `StopUnit` no bus** — confirma a 10ª rodada.
- **Descartado com evidência nesta rodada:**
  - a falha `org.gnome.SettingsDaemon.XSettings.service` — **idêntica** na sessão que
    **sobreviveu** (a do teste do `xrandr`);
  - a linha `gnome-session.target - GNOME Session is inactive` — também aparece na que
    sobreviveu (é o teardown da sessão **anterior**, não a morte desta) → red herring;
  - hang de GPU: journal do kernel limpo (0 `i915`/DRM HANG/reset);
  - a config do i3: `i3 -C` acusa só 12 `Duplicate keybinding` benignos (o
    `80_keybindings.conf` re-bindando `$mod+space`/`$mod+r` do Regolith);
  - os scripts dos módulos da polybar: nenhum mexe em sessão/display (`grep` por
    `systemctl`/`loginctl`/`pkill`/`gnome-session` só acha `is-active bluetooth.service`
    e o `powermenu.sh`).
- **Não é regressão do reboot de hoje:** o boot **-1** (02/dez → 14/dez) **já tinha o laço** —
  **158** `Regolith is launching i3` e `restart counter` em **157**, tudo na última hora antes
  do reboot. Lá a polybar aparece só como **vítima** (`Killing process … (polybar)` a cada
  ciclo) — o que a 10ª rodada registrou; a 11ª mostrou que ela é o **gatilho**.
- **Pista anotada:** o picom loga `win_bind_pixmap ERROR: Failed to get named pixmap for
  window 0x…(polybar…)` no boot -1 — a interação polybar × compositor existe, mas é
  **sintoma** do churn de janelas do laço, não causa medida.
- **Estado:** guarda nova **no working tree, SEM commit (p-01)**, esperando o teste de login.

### 13ª rodada (2026-12-14, ~22:06: CAUSA RAIZ — o `STOPPING=1` do `systemctl`)

- **A guarda de 60 s entrou e não resolveu** — e isso **derruba a hipótese de tempo**. O log do
  script: `guarda vencida: i3_uptime=61` e `subindo a polybar` às `22:03:32`; o teardown começa no
  **mesmo segundo** (`stop-sigterm` vencendo em `22:03:37`). Com 10 s ou com 61 s, cai igual.
- **Causa raiz, provada SEM login:** a `regolith-x11.service`
  (`/usr/lib/systemd/user/regolith-x11.service`) é **`Type=notify` com `NotifyAccess=all`** —
  **qualquer** processo do cgroup da sessão pode falar com o systemd pelo `NOTIFY_SOCKET`. Quem
  manda a mensagem fatal **não é a polybar**: são os **`systemctl`** que os módulos dela chamam
  (`bt-device-status.sh:37` → `systemctl is-active bluetooth.service`). O `systemctl` é um cliente
  curto do systemd e anuncia o próprio ciclo de vida no socket — **`STOPPING=1`** + `EXIT_STATUS=%i`
  (o literal está no binário dele; medido: 4 chamadas → 6× `STOPPING=1`, 5× `EXIT_STATUS=0` e
  1× `BARRIER=1`). Com `NotifyAccess=all`, o systemd aceita isso de qualquer processo do cgroup e
  conclui que a **sessão** está parando → **encerra a sessão inteira** (i3, picom, a barra).
  **Por que só no login:** o **i3 tira o `NOTIFY_SOCKET` do próprio ambiente** (a string está no
  binário dele) **depois** de rodar os `exec`/`exec_always` iniciais — então só o que sobe na janela
  de startup do i3 herda a variável (e o `99_polybar.conf` é um `exec_always`). Depois disso, nada
  que o i3 suba a tem: é por isso que a polybar rodada à mão no terminal nunca derrubou nada e que
  o `picom` de um `i3-msg restart` não tem a variável.
  Reprodução mínima, com 3 controles:

  | serviço | resultado |
  | --- | --- |
  | `Type=notify` + `NotifyAccess=all`, **sem** polybar | `active (running)` |
  | polybar **sem** notify (`Type=exec`) | `active (running)` |
  | `Type=notify` + `NotifyAccess=all` + **polybar** | `Got notification message from PID … (STOPPING=1)` → `stop-sigterm` → `stop-sigkill` → `Failed with result 'timeout'` — **igual à sessão** |

- **Por que a polybar à mão no terminal não derrubava:** o atalho de terminal é
  `systemd-run --user --scope $wm.program.terminal` → a polybar ficava num **scope próprio, fora do
  cgroup da sessão** → **sem `NOTIFY_SOCKET`** → nada a anunciar. É também por isso que "1 s ou 61 s
  dá no mesmo": **não é hora, é cgroup**.
- **Descartados nesta rodada:** o `pkexec` do `update-notifier` (aparece no mesmo minuto, mas é o
  update-notifier e também ocorre **depois** das quedas), `bluetoothctl` e `pactl` (linkam
  `libsystemd`, mas não mandam `STOPPING=1`), o `--reload` (sem ele também cai), o hang de GPU, a
  config do i3 e o `XSettings` (idêntico na sessão que sobreviveu).
- **Correção (working tree, SEM commit — p-01):** `unset NOTIFY_SOCKET` no topo do
  `i3/scripts/i3-polybar-reload.sh` — a polybar e os módulos dela deixam de alcançar o systemd da
  sessão. **Verificado de ponta a ponta, sem login:** o **script real** num serviço
  `Type=notify`+`NotifyAccess=all` (com `DISPLAY`) → `active (running)` **com a polybar de pé**; a
  polybar crua, sem o `unset`, morre igual. A guarda de 60 s **saiu** (era workaround da hipótese
  errada); o log de diagnóstico fica até a verificação numa sessão de verdade.
- **Alternativas consideradas e NÃO aplicadas:** drop-in com `NotifyAccess=main` (faria o systemd
  ignorar notify de não-main) — mexe no contrato da unit do distro; e
  `UnsetEnvironment=NOTIFY_SOCKET` na unit **quebraria** o `Type=notify` (o `regolith-session-x11`
  não conseguiria mandar `READY=1`).
- **VERIFICADO E FECHADO (2026-12-14, ~22:24–22:28):** o login no Regolith/X11 **ficou de pé**, com a
  barra subindo **1 s depois** do i3 (`22:24:06` i3 → `22:24:07` polybar, `NOTIFY_SOCKET=<vazio>`,
  `NRestarts=0`, janela da barra desenhada), e o **reload** (`i3-msg restart`) também passou: a sessão
  **não** reiniciou (mesmo i3/X, `ExecMainStartTimestamp` igual), a barra sumiu e voltou em 2 s, e o
  `sighup-watch` não pegou SIGHUP novo. O laço morreu: **60 lançamentos da sessão às 19h → 1** depois
  da correção.
- **Aparato desmontado:** log de diagnóstico tirado do script, drop-in `Restart=no` revertido
  (`Restart=always` de volta) e os instrumentos removidos (`sighup-watch`, `session-monitor`,
  `regolith-x11-debug` e o entry de debug do GDM). As **fontes** seguem versionadas nesta pasta, e os
  logs de runtime ficam em `~/regolith-debug/` (inclui o `polybar-reload.log` da verificação).
- **Falta:** **voltar o Regolith ao 3.5** (o `noble v3.4` era plano B de uma hipótese errada — a
  versão nunca foi o problema) e refletir o `unset NOTIFY_SOCKET` no runbook, já que é armadilha de
  setup.

### 14ª rodada (2026-12-14, ~22:47: o `pinentry` em loop e uma 2ª morte da sessão)

Depois da correção, dois problemas novos apareceram, na mesma sessão Regolith/X11:

- **Sintoma:** abrir o `nvim` (que dispara a YubiKey) → o `pinentry` aparece, a senha é digitada e
  **o prompt volta em loop** (a cada ~2 s). A sessão morreu **duas vezes** no meio disso
  (`22:46:43` e `22:47:27`) e o Dalton voltou para o i3 puro.
- **O loop (hipótese forte):** o módulo `gpg-key-status` da polybar (`status-gpg-key-expire.sh`,
  `interval = 5`) roda `gpg -k <email>` **a cada 5 s**; no log os prompts se repetem em ciclos de
  ~2 s (`p0`,`p1`,`p0`,`p1`…) — bate com o intervalo. Leitura: cada rodada abre/fecha a sessão com o
  cartão e **cancela o callback de PIN** da operação interativa (`PIN callback returned error: IPC
  call has been cancelled`), então o `nvim` re-tenta → novo prompt → loop. **Teste de 1 min:**
  comentar o módulo (ou subir o `interval`) e repetir o fluxo do `nvim`.
- **A morte da sessão:** assinatura **diferente** das anteriores — aqui houve **shutdown limpo** do
  gnome-session (`Stopping regolith-x11.service` → `gnome-session-shutdown.target` → dbus reiniciado
  → `Stopped`), com `Result=success` e `NRestarts=0`. O `gnome-flashback.service` parou **junto**
  (é o componente que o gnome-session encerra), não antes — ou seja, não foi ele que morreu sozinho.
  **Falta nomear o emissor do notify** (se for o mesmo mecanismo): com
  `systemctl --user log-level debug` o systemd loga `Got notification message from PID …`; ou um
  uprobe em `sd_notify` da `libsystemd`.
- **Módulo `gpg-key-status` ajustado (working tree, sem commit):** o script
  (`i3/scripts/status-gpg-key-expire.sh`) agora **cacheia** o valor em
  `~/.cache/i3-gpg-key-expire/` com **TTL de 12 h** e só consulta o `gpg` quando o cache vence
  — sempre com **`--batch`** (listagem nunca pede PIN). O valor sai de `--with-colons` (não
  depende do idioma, ao contrário do `grep 'exp…'` no texto localizado) e é o **menor
  vencimento futuro** entre primária e subchaves, ignorando revogadas/expiradas (a 1ª tentativa
  devolveu `-2337d`, de um subkey que expirou em 2020 e que a listagem normal esconde). O
  `interval` do módulo na polybar caiu de **5 s → 300 s**, e o shebang quebrado
  (`#/usr/bin/env zsh`) foi corrigido. Medido: 1ª rodada cria o cache (`2027-07-01`), 2ª rodada
  **não executa o `gpg`**, e os 3 formatos de label saem certos.
- **Mas o módulo NÃO é a causa do loop (medido):** o `gpg -k` — mesmo sem `--batch` — **não
  toca o cartão** (o `scdaemon`/`gpg-agent` não registram nada no journal). Os prompts de PIN do
  log são de **SSH** (`ssh sign request failed … <Pinentry>` + `scdaemon: app_auth failed`),
  então o loop vem de uma **operação de SSH sendo re-tentada** — o próximo passo é o lado do SSH
  (quem conecta no socket do `gpg-agent`/`SSH_AUTH_SOCK` e re-tenta).
- **A causa do "abrir o nvim triga a YubiKey" (medida, sem precisar de loop):** o `~/.gitconfig` tem
  `[url "ssh://git@github.com/"] insteadOf = https://github.com/` — **todo GitHub HTTPS vira SSH**
  (provado com `GIT_TRACE=1`: o `git ls-remote` executa `ssh git@github.com`), e o agente SSH é o
  `gpg-agent`, cuja **única chave é a do cartão** (`ssh-add -l` → `cardno:6250168`). O LazyVim vinha
  com `checker.enabled = true`, que faz `git fetch` nos plugins **no startup** → cada fetch é um SSH
  → o cartão → PIN. Com o PIN cacheado por só **60 s** (`gpg-agent.conf`: `default-cache-ttl 60`),
  quase toda abertura pede PIN; e fetches concorrentes cancelam o prompt um do outro → **loop**.
  O `commit.gpgsign = true` (com `signingKey = 05570C19E57F6BB4!` — o `!` = chave no cartão) também
  manda o cartão em **todo commit**.
- **Correção do checker (working tree, sem commit):** `checker.enabled = false` no
  `nvim/lazyvim/lua/config/lazy.lua` (com o porquê em comentário); atualizar plugins na mão com
  `:Lazy update`. Alternativa considerada: `enabled = true, concurrency = 1` (o lazy tem a opção) —
  manteria as checagens serializadas, mas o cartão continuaria sendo tocado ao abrir o nvim.
- **Estado:** a sessão atual é a **Regolith/X11** (com o fix do `unset NOTIFY_SOCKET`); o módulo de
  GPG foi ajustado (cache + `--batch`) e o checker do lazy desligado — falta o teste do `nvim`.

### 15ª rodada (2026-12-14, ~23:40: fechamento da noite)

- **O que fechou:** o loop do `pinentry` **não era** o módulo de GPG da barra (o `gpg -k` não toca o
  cartão — medido) e **não era** o `nvim` sozinho: era o **`checker` do LazyVim** (fetch dos 56
  plugins no startup) somado ao `insteadOf` do `gitconfig` (todo GitHub HTTPS → SSH) e à chave
  **no cartão**. Um prompt cancelado **à mão** não gera loop (medido: 4 prompts / 6 cancelamentos
  e a sessão seguiu); o loop tinha **28 prompts / 58 cancelamentos** em um minuto.
- **Ajustes no dotfiles (working tree, sem commit):** `checker.enabled = false`
  (`nvim/lazyvim/lua/config/lazy.lua`) e o `insteadOf` **comentado** (`git/gitconfig`, com o
  porquê e o "descomentar para voltar"). O remote do dotfiles é SSH, então não é afetado; push por
  HTTPS passa a pedir credencial (não há `credential.helper`).
- **Runbook atualizado** (§9 "Armadilhas conhecidas"): linha do laço de ~6 s + a nota do
  `NOTIFY_SOCKET` (por que só no startup engana) na tabela de sessão, e a subseção nova
  **"Cartão (YubiKey) / GPG"** (o `nvim` acendendo o YubiKey, o loop modal + emergência, o TTL de
  60 s, os três agentes SSH e o diagnóstico).
- **Ideia registrada:** `ideias/ssh-agents-do-chaveiro.md` — desligar os agentes SSH do chaveiro
  (`gcr-ssh-agent` e o autostart `gnome-keyring-ssh`), deixando só o `gpg-agent` dono do SSH.
- **Pendências:** **rollback do Regolith ao 3.5** (amanhã — o `noble v3.4` era plano B de uma
  hipótese errada) e os **commits** (6 arquivos de código + memória) depois do review do Dalton
  (p-01). Nada foi commitado nesta rodada.

### 16ª rodada (2026-12-15: a barra perdia 14 glifos — a fonte era v2)

- **Sintoma:** faltavam ícones na barra — split h/v/stacked, teclado/mouse/fone de BT, CPU e
  som mudo.
- **Causa:** a fonte versionada no dotfiles (`fonts/nerdfonts-firacode-regular.otf`) era da
  **geração v2** do Nerd Fonts (só a faixa PUA do BMP), e o config usa glifos da **v3**
  (Octicons, Material Design Icons, Codicons). A polybar logava `Dropping unmatched character`
  para **14 glifos** — incluindo **2 módulos que ainda não tinham aparecido** (apt-updates e
  bambu). O terminal também usa a mesma fonte (`term/terminalrc`: `FontName=FiraMono Nerd Font 12`),
  então também perdia.
- **Por que não fallback:** a ideia inicial era acrescentar o `Symbols Nerd Font` (v3) como
  fallback (a polybar itera as fontes e usa a 1ª que desenha o glifo). O Dalton preferiu **fonte
  única**, para ficar igual em **todas** as máquinas que o dotfiles alimenta.
- **O que a troca exigiu:** a v3 **removeu a faixa antiga do Material Design Icons**
  (U+F500–U+FD46) e mudou para o plano 15; 4 codepoints do dotfiles caíam lá. Todos são **código
  morto** (o `netskope-mitm-status.sh` não é referenciado em lugar nenhum; os defaults do
  `bt-device-status.sh` nunca são usados — o config sempre passa `$2`/`$3`; 2 estão num
  comentário), mas foram remapeados para os equivalentes v3: `F7CA→󰋋F02CB` (`md-headphones`),
  `FCCC→󰟎F07CE` (`md-headphones_off`), `F997→󰒘F0498` (`md-shield`), `FBA3→󰚥F06A5`
  (`md-power_plug`).
- **Feito (commit `2b15f03`):** `fonts/nerdfonts-firamono-regular.otf` (v3.5.1) — **mesmo nome de
  família** (`FiraMono Nerd Font`), então **nenhum config muda** (barra, rofi, terminal,
  powermenu); arquivo renomeado (o antigo dizia "firacode", mas a fonte sempre foi Fira Mono).
- **Verificação:** inventário dos glifos usados — os **52** estão cobertos (**0 `Dropping`**); a
  barra recarregada mostra os ícones; `split-status`/`bt-device-status.sh` rodados na mão devolvem
  os glifos certos.
- **O susto do `fc-cache` (e a lição):** logo depois da troca, o `xfce4-terminal` ficou com a **tela
  em branco** e o seletor de fontes do GTK só mostrava **caixinhas**. Não era a fonte: o arquivo
  estava íntegro (md5), o **Pango** desenhava perfeito, um terminal **novo** desenhava perfeito e o
  Pango listava **1 família** para "fira". Causa: o **`fc-cache` reescreve os arquivos de cache do
  fontconfig**, e os apps que já estavam abertos têm esse cache **mapeado em memória** — reescrito
  por baixo, o app lê lixo e desenha em branco/caixinha. Conserto: **reiniciar os apps** (o
  `xfce4-terminal` voltou sozinho, sem mexer em config). Lição registrada no runbook §9.
- **Confirmação útil:** o `super+Return` abre o **`xfce4-terminal`** (`wm.program.terminal:
  xfce4-terminal` no `Xresources`; o binding é `$mod+Return exec --no-startup-id systemd-run --user
  --scope $wm.program.terminal`). O "outro" terminal que apareceu na sessão era um `gnome-terminal`
  aberto por engano no diagnóstico (`x-terminal-emulator` → `gnome-terminal.wrapper`, o *default* do
  Regolith).
- **⚠️ Atualizar na OUTRA máquina:** `git pull` + **`fc-cache -f ~/.fonts`** e **reabrir os apps
  gráficos**. A fonte é versionada em `fonts/` e linkada em `~/.fonts`; sem o `fc-cache`, o
  fontconfig fica com o cache antigo e os ícones continuam faltando.

### 17ª rodada (2026-12-15, sessão 2: o namespace legado, bluetooth, wallpaper e os looks)

- **A underline do workspace não seguia o tema** porque a linha 64 do polybar lia
  `${xrdb:i3-wm.client.focused.color.border:#fba922}` — namespace **`i3-wm.*`**, que o Regolith
  3.x não usa (ele usa `wm.*`). Caía no fallback laranja. Corrigido para
  `wm.client.focused.color.border` → roxo do dracula (`#bd93f9`), e agora **acompanha o look**
  (verificado por pixel: 54 de `#bd93f9`, 0 de `#fba922`).
- **O `~/.Xresources` era legado inteiro** (namespace `i3-wm.*`; nada o lia — o Regolith usa
  `wm.*` e o dotfiles não tem um `i3/config` plano). Das 11 chaves, 9 eram duplicatas antigas do
  `i3/regolith/Xresources` (ou substituídas pelos `bindsym` do `80_keybindings.conf`) e 2 estavam
  **perdidas**: `i3-wm.program.bluetooth` (o `super+b` abria o Control Center, não o
  `rofi-bluetooth.sh`) e `gnome.terminal.audible-bell`. **Removido** (arquivo + link +
  `install.conf.yaml`).
- **Bluetooth:** `super+b` fica no Control Center; **`super+shift+b`** passa a abrir o menu do rofi
  (`rofi-bluetooth.sh`). O REBOOT que estava nessa tecla foi para `wm.binding.reboot: F34`
  (tecla-morta; o reboot segue no powermenu). ⚠️ **Uma tecla-morta por bind desligado** — reusei o
  `F35` (do `split_v`) e o i3 acusou `Duplicate keybinding`; corrigido para `F34`.
- **Wallpaper:** o `regolith.wallpaper.*` foi para o `Xresources` do usuário (vence o look, que é
  mergeado antes) e ganhou as chaves de **lockscreen** (`regolith.lockscreen.wallpaper.*`) — sem
  elas a tela de bloqueio seguia o tema. Aplicado no xrdb + gsettings (desktop e screensaver).
- **Seletor de look:** **`super+alt+l`** (`20_ilia`), o dotfiles não mexeu. Roda
  `regolith-look-selector` (script: `regolith-look list | ilia -p textlist` → `regolith-look set`).
- **Looks:** só 3 instalados (`default`, `dracula`, `lascaille`) — **12 disponíveis** no repo
  (`noble/v3.4`): `ayu`, `ayu-dark`, `ayu-mirage`, `blackhole`, `gruvbox`, `i3-default`, `nevil`,
  `nord`, `solarized-dark`. Cada um é um pacote (`regolith-look-<nome>`) e puxa tema GTK + ícones
  + Nerd Font. **Instalar todos** — mas só **depois do rollback pro 3.5**, para não misturar as
  versões.
- **Pendências:** o **rollback para o `noble/3.5`** (o próximo passo) e, depois, instalar os looks.

### 18ª rodada (2026-12-15, sessão 2: o rollback para o `noble/3.5`)

- **Feito:** o repo voltou ao **`noble v3.5`** (o `regolith.list.v35.bak` restaurado) → `apt update`
  → `apt full-upgrade` (com `--force-confdef/--force-confold` para não travar em prompt de config).
  Resultado: **59 upgraded, 6 newly installed, 0 to remove** — `/etc/regolith/version` agora é
  **`REGOLITH_VERSION=3.5`** (os `regolith-*` em `4.13.1`; `regolith-desktop` `4.11.0`).
- **A 1ª tentativa falhou** (exit 100): 3 `libgphoto2-*` deram **404** no `security.ubuntu.com`
  (mirror dessincronizado) — o retry passou (o mesmo arquivo voltou 200); os 355 MB já baixados
  ficaram em cache.
- **O `full-upgrade` leva junto os pendentes das outras fontes** (o runbook §3.2 já avisa): subiram
  também `kubectl`, `google-cloud-cli`, `teamviewer-host` e `libgphoto2-*`.
- **`regolith-i3-i3xrocks` NÃO voltou** (a barra do Regolith segue fora — sem i3bar dobrado). A
  sessão e a polybar ficaram de pé durante o upgrade.
- **Efeito colateral:** o `needrestart` tentou reiniciar o **`falcon-sensor`** (CrowdStrike) e o
  `ExecStartPre` (`falconctl -g --cid`) falhou com `219/CGROUP` → o unit ficou `failed`, mas os
  processos originais seguiam vivos (o sensor **nunca reiniciou de fato**). O `falconctl -g --cid`
  funciona agora → o **reboot** deve subir o unit limpo.
- **Pendências:** o **reboot** (aplica os restarts deferidos de `dbus`/`gdm`/`logind`, sobe o
  falcon-sensor e **testa a sessão X11 no 3.5** — §10) e, depois, **instalar os 9 looks**.

### 19ª rodada (2026-12-15, sessão 2: o logout do powermenu)

- **Sintoma:** o "Logout" do powermenu (`super+p`, `i3/scripts/powermenu.sh`) **não saía** — só
  "recarregava tudo" (a sessão voltava). O Dalton teve que sair pelo `super+shift+e`.
- **Causa:** o item fazia `i3-msg exit` — que **mata o i3**, o processo principal da
  `regolith-x11.service`. Com o **`Restart=always`** da unit (o mesmo da 13ª rodada), o systemd
  **reinicia a sessão** em vez de sair. São os **2 restarts espúrios** que apareceram no login de
  11:48 (`Scheduled restart job, restart counter 1/2`) — que eu tinha atribuído ao logout em si.
- **Fix:** `gnome-session-quit --logout --no-prompt` (o mesmo que o `super+shift+e` do Regolith usa,
  e que funciona). `--no-prompt` porque o menu já é a escolha explícita (não tem campo de
  digitação). O **Restart** e o **Shutdown** foram alinhados no mesmo caminho
  (`gnome-session-quit --reboot`/`--power-off`), no lugar do `systemctl` — shutdown limpo da sessão.

### 20ª rodada (2026-12-15, sessão 2: o módulo do Netskope, o ícone do wired e os looks)

- **Módulo do Netskope na polybar** (`[module/netskope]`, no fim do `modules-right`, **antes do
  `power`** — lugar fixo, que não anda com os módulos dinâmicos): o **escudo** diz o estado —
  **cheio** (`md-shield`, U+F0498) = túnel **ativo**; **vazado** (`md-shield_outline`, U+F0499) =
  cliente existe, túnel fora; **nada** = a Netskope **não existe** na máquina (o script **sai
  calado** — imprime uma linha vazia — para a **mesma config** rodar em máquinas com e sem
  Netskope). **Sem underline.** `click-left` → o detalhe (Status + enviado/recebido);
  `click-right` → **reinicia o cliente** (os **dois** serviços — ver a nota).
- **`netskope-mitm-status.sh` reescrito**: detecta o binário, faz **uma** leitura do `show-pa` e
  imprime o escudo (ou a linha vazia). *(Antes: `while true` + `sleep 0.5` + duas leituras, e
  **sem** a detecção.)* O `module-detail.sh` ganhou o caso `netskope`.
- **O cartão do clique esquerdo** (`module-detail.sh netskope`): além do `show-pa` (Status +
  tráfego), lê o **`show-config`** e mostra protocolo, gateway, **IP · POP**, gateway do Private
  Access, organização, perfil, steering e a data da config. O cartão é **sempre acionável**: o botão
  **"Atualizar config"** fica **fixo** (o aviso do cliente é permanente — ver o bullet abaixo — então
  não vale condicioná-lo, e o cartão **não** mostra mais a linha do aviso). O `notify-send -A`
  acrescenta o botão e implica `--wait`; o `-t 20000` é a janela do botão (o cartão some sozinho como
  os outros). Ao clicar, roda o `update-config` e
  **relê** a config para dizer se mudou — `config atualizada: … (antes: …)` ou `sem mudança — Config
  Updated segue …`. *(A saída crua do CLI — "Update configuration in progress.... /
  startConfigUpdate->bNeedUpdate=1" — não diz se aplicou; foi o que o primeiro teste mostrou.)*
  **Três armadilhas do CLI** (custaram o debug): (1) o `show-config` é **assíncrono** — uma chamada
  boa dispara um dump e a seguinte responde só "in progress" → precisa de **retentativa** (helper
  `ler_config`); (2) ele indenta com **TAB** e o `campo()` do `module-detail.sh` só aceitava espaço
  → `[[:space:]]`; (3) o CLI **serializa** as chamadas — em paralelo o par leva **10 s** contra
  **4,9 s** em sequência (o `show-pa` sozinho é sempre **2,0 s**). O `netskope-mitm-status.sh` ganhou
  `timeout 6` no `show-pa` (cliente pendurado → escudo vazado, em vez de travar a barra).
- **⚠️ O aviso "configuration update available" não limpa** (15/12): clicar em **Atualizar config**
  **dispara o sync de verdade** (o log do agente mostra `FORCE_UPDATE_CONFIG` →
  `ConfigSync Synchronize Configuration started`), mas a config **não muda** — o
  `configUpdateTimestamp` do `nsconfig.json` fica igual e o log do CLI diz `validateConfig value no
  change: 1`; o aviso **volta** no sync seguinte (`IS_CONFIG_UPDATE_AVAILABLE` a cada ~1 min). É um
  ciclo do **lado do cliente/tenant**, não da máquina — o cartão reflete isso ("o cliente segue
  anunciando atualização disponível") e o botão fica **permanente**. O campo `Config Updated` do
  `show-config` é exatamente o `configUpdateTimestamp` do `/opt/netskope/stagent/nsconfig.json`.
- **O teste do cartão, sem tocar no cliente real**:
  `plans/projeto/regolith-i3-no-ubuntu/testa-cartao-netskope.sh` — monta um `stAgentCli` e um
  `notify-send` de mentira (com estado) e cobre os **4 caminhos** em segundos: sem mudança, mudou,
  releitura não veio e sem clique. Existe porque o caminho "a config **mudou**" **não dá pra
  provocar** no cliente de verdade (quem decide é o gateway) e o `update-config` real mexe no cliente
  corporativo. Ele **regenera** a cópia do `module-detail.sh` a cada execução (troca só a linha do
  binário), então não tem cópia velha pra desatualizar — e o teste foi provado pegando uma regressão
  de propósito (mensagem trocada → `FALHA` e exit 1).
- **⚠️ O cliente da Netskope tem DOIS serviços** e **se dessincroniza**: o daemon (`stagentd`,
  serviço de **sistema**) e o agente do usuário (`stagentapp`, unit de **usuário**) são processos
  separados — reiniciar **só o daemon** deixa o CLI com `Failed to connect to Netskope Client
  service` (mesmo com os dois `active`). **O "reboot do cliente" reinicia os dois.** *(O detalhe
  operacional está no `work/conhecimento/netskope-cliente.md` — é assunto corporativo.)*
- **Ícone do `wired-network`**: o globo (fa-globe) → o **conector RJ45** (`md-ethernet`, U+F0200),
  para não confundir com o `internet` (que usa a nuvem).
- **Looks**: os **9 que faltavam** instalados — agora **12** (`ayu`, `ayu-dark`, `ayu-mirage`,
  `blackhole`, `default`, `dracula`, `gruvbox`, `i3-default`, `lascaille`, `nevil`, `nord`,
  `solarized-dark`); cada um traz o tema GTK + ícones + **Nerd Font v3.5.1**. O look ativo virou
  **`ayu-dark`** (o seletor é o **`super+alt+l`**, que escreve a escolha no `Xresources`).
- **Handoff:** o **TeamViewer** e o **cliente Netskope** são assuntos de **máquina corporativa** e
  ficam no bucket **`work/`** (`conhecimento/teamviewer-corporativo-headless.md` e
  `conhecimento/netskope-cliente.md`) — **não** no plano público.
- **O reboot de fechamento (15/12 13:40) validou o conjunto**: a sessão X11 nasceu **no boot** e em
  **3.5** (Xorg 13:41:06, i3 13:41:08), o **`falcon-sensor` subiu `active`** (vinha `failed` desde o
  upgrade — o `ExecStartPre` falhava), o **cliente da Netskope conectou** (`Status: Connected (User
  Tunnel)` — o par daemon+agente nasceu junto) e o **escudo ficou cheio** na barra.

### 21ª rodada (2026-12-15: a máquina pessoal recebe o pull e os looks)

- **Pull**: `62734d6` → `29cf1b7` (22 commits da máquina do trabalho: fixes da sessão,
  fonte v3, limpeza do `Xresources`, powermenu, wired, Netskope, look `ayu-dark` etc.).
  `origin` já era **SSH** (`git@github.com:daltonmatos/dotfiles.git`) — nada a trocar.
- **`fc-cache -f ~/.fonts`** rodado (exigido pela 16ª rodada; o cache tinha um arquivo
  inválido e foi refeito; apps gráficos abertos podem precisar ser reabertos). Observação:
  o `fonts/` desta máquina tem 29 arquivos antigos **não versionados** (Nerd Fonts v3.4.0)
  e o fontconfig ainda resolve `FiraMono Nerd Font` para `fonts/FiraMonoNerdFont-Regular.otf`
  (v3.4.0), não para o `fonts/nerdfonts-firamono-regular.otf` v3.5.1 versionado; **os dois
  cobrem os glifos usados** (0 faltando no inventário de amostra), por isso ficou como
  decisão pendente de limpeza.
- **`~/.Xresources`**: o symlink legado ficou quebrado depois que o arquivo saiu do repo;
  removido (a limpeza da 17ª rodada).
- **Looks**: instalados os 10 que faltavam
  (`regolith-look-{ayu,ayu-dark,ayu-mirage,blackhole,gruvbox,i3-default,lascaille,nevil,nord,solarized-dark}`)
  — **12 looks** no total, como na máquina do trabalho.
- **`regolith-look refresh`** aplicado: look **ayu-dark**, `wm.client.focused.color.border`
  passou a `#73B8FF` (azul do ayu, lido pelo namespace `wm.*`), wallpaper e lockscreen no
  `gsettings` (desktop e screensaver) apontando para o `nature-sunrise…jpg` do dotfiles,
  GTK `Ayu-Dark` e ícones `Arc`; `wm.binding.reboot: F34`/`split_v: F35` no xrdb.
- **Validação**: polybar recarregada (`pgrep -cx polybar` = 1, i3 = 1), barra desenhando a
  underline azul e os glifos; BT reais `headset OFF`/`mouse ON 85%`/`keyboard ON 100%`;
  Netskope sai calado (linha vazia, cliente inexistente); sintaxe ok nos scripts; `rofi`
  + `bluetoothctl` + `rfkill` presentes para o `super+shift+b`. Working tree limpo (só os
  untracked antigos de `fonts/` e `__pycache__/`).
- **Depois do pull**, a máquina do trabalho ainda empurrou `dd9d0e2`..`e89bd58` (o cartão
  da Bambu com retentativa à conexão MQTT recusada + runbook/memória); integrados no rebase
  deste commit (`origin/master` = `e89bd58` + esta rodada).

### 22ª rodada (2026-12-16: o resize mode volta para o "r")

- **O resize mode existia no `super+u`** (desde a rodada em que o `super+r` virou o launcher de
  apps) e o Dalton não o achava — a memória muscular do i3 é o **`super+r`**. Decisão: o atalho
  vai para **`super+shift+r`** (`wm.binding.resize_mode: Shift+r`), mantendo o "r" de [R]esize.
- **O `super+shift+r` era o "Refresh Session"** (`regolith-look refresh`,
  `/usr/share/regolith/i3/config.d/55_session_keybindings:18`) → foi para **`super+alt+r`**
  (`wm.binding.refresh: Mod1+r`; o `super+alt` só tinha q/space/l/comma/setas).
- **O `super+e` (`rofi -show run`) saiu**: casa só com o nome do binário e não aceita argumento
  (um terminal resolve). O `i3/scripts/rofi-launcher.sh` ficou só com o `apps` — e o binding
  perdeu o argumento.
- **Validação na sessão** (`i3-msg -t subscribe -m '["mode"]'` + `xdotool`, depois de
  `xrdb -cpp … -merge` + `i3-msg reload`): o **`super+u` não emite evento nenhum** (bind antigo
  morto), o **`super+shift+r` emite `{"change":"Resize Mode"}`** e o `Escape` volta pro
  `default`; o `super+alt+r` rodou o refresh de verdade (os `/run/user/1001/regolith-*` foram
  regravados) e **não desfez** a chave (`xrescat` segue `Shift+r` — o merge do look passa antes
  do `Xresources` do usuário, como o arquivo documenta).
- **O `resize` em si**: com a janela **sozinha** no workspace não dá pra provar — o i3 estica a
  única janela de volta (2560x1054 antes e depois). **Validado à mão pelo Dalton (16/12)**: o
  modo funciona (o partial é o do Regolith, intacto).
- **Observação (não é bug)**: o `xrdb` avisa `"wm.program.browser" on line 90 overrides entry on
  line 38` — é o `Xresources.d/machine` (não versionado) sobrescrevendo o `chromium` do repo
  **de propósito** (`google-chrome-stable` nesta máquina).
- **Bônus da rodada — o `Print` do flameshot (2026-12-16)**: a tecla estava caindo no
  `gnome-flashback-media-keys` (grab do schema do flashback) — "piscava a tela" e salvava em
  `~/Pictures`. Corrigido com o `gsettings` do §8.2 + `i3-msg reload` + restart do daemon, e
  validado pelo evento de binding do i3 (`{"symbol":"Print","command":"exec flameshot gui"}`).
  Detalhe na seção dos atalhos.
- **Fontes da máquina pessoal (fechado pelo Dalton, 16/12)**: os 29 arquivos **não versionados**
  (Nerd Fonts v3.4.0, que o fontconfig preferia ao `fonts/nerdfonts-firamono-regular.otf`
  v3.5.1 versionado) foram resolvidos por ele na máquina pessoal — o item saiu do "Próximo
  passo" (a 21ª rodada tinha deixado a limpeza como decisão pendente).
- **Aplicado na máquina pessoal (16/12)**: `xrdb -cpp /usr/lib/regolith/regolith-xres-cpp
  -merge ~/.config/regolith3/Xresources` + `i3-msg reload` (xrescat `Shift+r`/`Mod1+r`),
  `gsettings set org.gnome.gnome-flashback.keybindings screenshot '[]'` + restart do
  `gnome-flashback-media-keys`. Validado na sessão: `super+shift+r` → evento de mode
  `Resize Mode`, `Escape` → `default`; `super+e` sem binding; `Print` → `exec flameshot gui`
  (flameshot abriu); `super+alt+r` → `exec --no-startup-id /usr/bin/regolith-look refresh`
  (rc=0, chaves preservadas); i3 e polybar = 1.

### 23ª rodada (2026-12-16: o picom sai do dotfiles)

- **Decisão do Dalton**: ficar com o `picom.conf` **default dos looks** do Regolith; o
  dotfiles não mantém config de picom. Removidos `picom/picom.conf`, o link em
  `install.conf.yaml` (`~/.config/picom/picom.conf`) e, na máquina pessoal, o symlink
  `~/.config/picom/picom.conf` + o diretório vazio `~/.config/picom`.
- **Efetivo (inalterado)**: `picom --config /usr/share/regolith-look/ayu-dark/picom.conf`,
  via `regolith-compositor-picom.service` (`/usr/share/regolith-compositor/init:14-20`: 1º
  `~/.config/regolith3/picom/config` se existir, senão `regolith.compositor.picom.config`
  do look). O `picom.conf` antigo do dotfiles era config morta (nunca era lido porque o
  init sempre passa `--config`) e ainda emitia warnings de depreciação no picom v12.5
  (`xinerama-shadow-crop`, especificadores `@:c`/`@:32a`).
- **Pendência na máquina do trabalho**: o `git pull` não apaga symlink; rodar
  `rm ~/.config/picom/picom.conf && rmdir ~/.config/picom` lá (ou só remover o link).

### 24ª rodada (2026-12-16: status de brilho na polybar)

- **Desenho (decidido pelo Dalton)**: em vez de binds nas teclas de brilho do notebook,
  um módulo na barra: **some com a tampa fechada**; com a tampa aberta mostra ícone +
  porcentagem (0–100%); **scroll** sobe/desce o brilho.
- **Implementação**: `i3/polybar/scripts/brightness.sh` (`show|inc|dec`) + `[module/brightness]`
  no `i3/polybar/config` (custom/script, `interval = 1`, `format-padding = 1`,
  `format-background = ${colors.background-alt}`), em `modules-right` entre
  `battery-health` e `sound`. Ícone `󰃠` (U+F00E0, Material `md-brightness`), passo **10%**
  com clamp 0–100. Lê `brightness`/`max_brightness` de `/sys/class/backlight/intel_backlight`
  (fallback: primeiro `/sys/class/backlight/*`); tampa fechada lida em
  `/proc/acpi/button/lid/*/state` → linha vazia (mesmo padrão do Netskope).
- **Escrita sem sudo**: `busctl call org.freedesktop.login1 /org/freedesktop/login1/session/auto
  org.freedesktop.login1.Session SetBrightness ssu backlight intel_backlight <valor>` —
  testado (7500 → 3750 → 7500), sem precisar de `xbacklight`/`brightnessctl`.
- **Testes**: `brightness.sh show` com a tampa fechada = linha vazia; cópia temporária com
  tampa "aberta" validou `show` (`󰃠 100%`), `dec` (7500 → 6750 → 90%), `inc`
  (6750 → 7500 → 100%), clamp no 100% e no 0% (12× `dec` → 0); restaurado 7500.
  Polybar recarregada (1 polybar) e barra refeita sem o módulo (tampa fechada).
  **Validado com a tampa aberta (16/12)**: eDP-1 voltou ativo (`dpms=On`,
  `brightness=6750/7500`, `actual=6750`), o módulo apareceu entre o coração da bateria e
  o volume (`󰃠 90%`); scroll down → 6000/80% (sysfs e `actual_brightness` mudaram), scroll
  up 2× → 7500/100%, scroll down 2× → 6000/80%; restaurado 6750/90%. Polybar/i3 = 1.
- **Listra de fundo (16/12): tentado flipar e revertido.** Chegamos a trocar o fundo dos
  módulos fixos à esquerda do `brightness` (e descobrimos que o `internal/network`
  ignora `format-background` — só `format-connected-background`/
  `format-disconnected-background` funcionam), mas o `brightness` é **dinâmico**
  (some com a tampa fechada): fechado, a alternância original já volta
  (`battery`+`battery-health` alt → `sound` bg), então o certo é reverter. Com a tampa
  **aberta**, o `brightness` (alt) encosta no `battery-health` (alt) e repete a cor —
  trade-off aceito pelo Dalton (16/12).

### 25ª rodada (2026-12-16: staleness do módulo da Bambu)

- **Problema**: se a impressora cai no meio (Wi-Fi/desligada), o módulo ficava com o
  último texto (`RUNNING`/camadas); o `tail = true` mantém o label anterior e o
  `mosquitto_sub` pode ficar pendurado no TCP.
- **Implementação** (`i3/scripts/bambu-status.sh`, agora `#!/bin/bash`): watchdog com
  `read -t` no loop que lê o `jq`; `STALE=${BAMBU_STALE_SECS:-20}`. Timeout (>128)
  reseta `online/estado/camada/total/minutos` e imprime linha vazia (offline =
  invisível), mantendo o stream aberto — o próximo relatório mostra o módulo de
  novo sem reiniciar. EOF (mosquitto_sub/jq saíram) limpa e sai (polybar reinicia);
  o script imprime linha vazia no startup (não herda label velho). O pedidor
  periódico de `pushall` passou a subir com stdout/stderr em `/dev/null` (um
  `sleep 120` órfão não segura mais o pipe).
- **Teste com MQTT falso** (shims de `mosquitto_sub`/`mosquitto_pub`, `BAMBU_STALE_SECS=3`):
  `+00s` vazio (start), `+00s` `RUNNING 12m 10/50`, `+01s` parcial atualiza
  `camada=11`, `+04s` timeout → vazio, `+07s` `IDLE` → só ícone, `+09s` timeout →
  vazio. Com a impressora real e a polybar recarregada, o módulo segue mostrando
  `󰐫 28m 47/52`; 1 polybar, 1 `mosquitto_sub`.

### 26ª rodada (2026-12-16: a linha do powermenu segue o look)

- **Pedido do Dalton**: a linha vermelha embaixo do powermenu (`listpick.rasi`,
  `window { border: 0px 0px 4px 0px; border-color: @ac; }`) acompanhar o tema atual,
  como o underline do workspace focado (`i3/polybar/config:64` lê
  `wm.client.focused.color.border`).
- **Implementação** (`i3/scripts/powermenu.sh`): lê `xrescat wm.client.focused.color.border
  '#fba922'` (fallback `#fba922`, o mesmo da polybar) e passa `-theme-str "* { ac:
  ${ACCENT}; } inputbar { ... } prompt { ... }"`; agora `ac` = `#73B8FF` no ayu-dark
  (antes `#e53935` hardcoded em `i3/rofi/dialogs/colors.rasi:9`) e acompanha qualquer
  look via `regolith-look refresh`/xrdb. `bg`/`bga`/`fg` do `colors.rasi` continuam
  como estavam; o helper `rofi-colors.sh` para os outros pickers segue ideia no runbook.
- **Testado**: `sh -n` ok; rofi falso capturou `-theme-str * { ac: #73B8FF; } ...`;
  `xrescat` vazio → fallback `#fba922`; `rofi -dump-theme` resolveu `ac` para
  `rgba(115,184,255,100%)`; powermenu real em dry-run aberto com screenshot: os 4px de
  baixo da janela (`y=274..277`) = `srgb(115,184,255)` = `#73B8FF`; `Escape` fechou sem
  executar nada.

### 27ª rodada (2026-12-16: Super+Space e super+r seguem o look)

- **Pedido do Dalton**: aplicar a mesma cor do look no `super+space` (menu de janelas).
- **Implementação**: `i3/scripts/rofi-launcher.sh` ganhou os modos `apps` (default,
  `super+r`) e `windows` (`super+space`), lê `xrescat wm.client.focused.color.border
  '#fba922'` (fallback `#fba922`) e passa `-theme-str "* { ac: ${ACCENT}; }"`; o bind do
  `super+space` em `80_keybindings.conf` deixou o rofi direto e passou a chamar
  `~/.i3/scripts/rofi-launcher.sh windows` (o parser do i3 não aceita aspas/`{}`/`[]` no
  `-theme-str` sem script). O `super+r` usa o mesmo script e também passou a acompanhar o
  look.
- **Testado**: rofi falso capturou os args dos dois modos (`* { ac: #73B8FF; }`; com
  `xrescat` vazio → `#fba922`); `i3-msg reload` e o evento de binding de `super+space` =
  `exec --no-startup-id ~/.i3/scripts/rofi-launcher.sh windows`; screenshot do menu de
  janelas (`1280x280`): últimas 4 linhas (`y=276..279`) = `srgb(115,184,255)` =
  `#73B8FF`; `super+r` (`600x510`) idem (`y=506..509`); `Escape` fechou os dois;
  i3 = polybar = 1.

### 28ª rodada (2026-12-16: polish visual do powermenu e do super+space)

- **Pedido do Dalton**: deixar as duas janelas (powermenu e menu de janelas do
  `super+space`) mais bonitas.
- **`i3/rofi/dialogs/powermenu.rasi` (novo)**: importa `listpick.rasi` e sobrescreve
  só o layout do power menu — 320px, `border-radius: 8px` na janela, `mainbox` padding
  8/spacing 8, `inputbar` radius 6/padding 8×12, `listview { lines: 3; fixed-height:
  false; spacing: 4px; }` (o menu tem 3 itens; sem área vazia), `element` padding
  8×10/radius 4 e item selecionado com texto na cor `ac` do look (fundo `@bga`).
  `powermenu.sh` passou a usar `powermenu.rasi` como default (`ROFI_THEME` continua
  sobrescrevendo).
- **`i3/rofi/dialogs/listpick-wide.rasi`** (super+space): 800px (era 50% = 1280px em
  2560), mesmos cantos/paddings/radius, `entry { placeholder: "Filtrar janelas…"; }`,
  `listview { lines: 6; fixed-height: false; spacing: 4px; }` (a janela encolhe para o
  número de janelas), selected com texto `ac`; `element-icon` padding 0 mantido.
- **Validado por screenshot real**: powermenu `320x188` (sem área vazia; Uptime + 3
  itens, Logout selecionado em azul), super+space `800x146` com 2 janelas (sem área
  vazia; placeholder visível; BambuStudio selecionado em azul); `Escape` fechou os
  dois; sintaxe ok; `i3 = polybar = 1`.
- **Transparência (pedido em seguida)**: `powermenu.rasi` e `listpick-wide.rasi`
  sobrescrevem `bg: #272727E6` e `bga: #383838E6` (~90% de opacidade; `transparency:
  "real"` já vem do `listpick.rasi` e o picom compõe). O `bga` sobre o `bg` deixa
  inputbar/selecionado quase opacos (o `askpass` ainda existia, mas foi removido na
  29ª por falta de uso). Validado por `-dump-theme` (rgba 90%) e screenshot do root
  (texto do terminal aparecendo de leve atrás).
- **`super+r` apps (`launcher.rasi`)**: pedido seguinte — é o menu de apps (rofi drun);
  recebeu o mesmo polish/transparência: 640px, cantos 8px, `inputbar` radius 6,
  placeholder “Buscar aplicativo…”, `lines: 8` com `fixed-height: false`, selected com
  texto `ac`, `bg`/`bga` `#272727E6`/`#383838E6`. Validado por screenshot real:
  `640x410`, borda inferior `y=406..409` = `#73B8FF`, texto do terminal atrás sutil;
  `Escape` fechou. `super+space`/`powermenu` ficaram como estavam.
- **Ícone do filtro do super+r**: o `display-drun` em `i3/rofi/config.rasi:9` usava
  U+E9CC (não existe na FiraMono Nerd Font v3 → quadradinho quebrado no campo);
  trocado para U+F003B (`󰀻`, md-apps, o mesmo `i3xrocks.label.app_launcher`), validado
  no screenshot do topo do `super+r`.

### 29ª rodada (2026-12-16: askpass sai, rofi base/bluetooth e ilia por CSS override)

- **`askpass.sh`/`askpass.rasi` removidos**: verificado sem uso (`SUDO_ASKPASS` não
  está em env/arquivos de config; último caller era o `rofi-menu` antigo, removido no
  `e79a4e4`; `sudo` no terminal usa o tty).
- **Rofi base**: `colors.rasi` centralizou o fundo translúcido (`bg: #272727E6`,
  `bga: #383838E6`; `ac` segue fallback vermelho) e `listpick.rasi` ganhou o polish
  (360px, radius 8, inputbar radius 6/padding 8×12, placeholder “Buscar…”, `lines: 7`,
  `fixed-height: false`, `spacing: 4px`, element padding 8×10/radius 4, selected fundo
  `bga` + texto `ac`, `element-icon` padding 0). `powermenu.rasi`, `listpick-wide.rasi`
  e `launcher.rasi` agora só sobrescrevem tamanho/linhas/placeholder (blocos
  `* { bg/bga }` duplicados removidos).
- **`rofi-bluetooth.sh`** (`super+shift+b`): lê `wm.client.focused.color.border` via
  `xrescat` (fallback `#fba922`) e passa `-theme-str "* { ac: ${ACCENT}; }"` nas duas
  chamadas (menu principal e device); sem `-theme`, usa `config.rasi` → `listpick.rasi`
  base. Validado por screenshot: `360x366`, cantos/transparência, selecionado azul,
  borda inferior `#73B8FF`; `Escape` fechou.
- **Ilia (original do Regolith) via override**: `i3/regolith/Xresources` ganhou
  `ilia.stylesheet: ~/.config/regolith3/ilia.css` (o `~/.config/regolith3` é symlink
  para `i3/regolith`) e o novo `i3/regolith/ilia.css` estiliza todos os launchers do
  ilia (apps, windows, terminal, tracker, keybindings, seletor de look): fundo
  `#272727`, selecionado `#383838` com texto `#73B8FF`, cantos 8px, borda inferior 4px
  `#73B8FF`, `.filter_entry` radius 6, fonte FiraMono 10pt, notebook. O ilia GTK **não
  tem transparência real** (janela opaca); o resto acompanha o vocabulário do rofi.
  Validado aplicando xrdb + `i3-msg reload`, conferindo
  `xrescat ilia.stylesheet = ~/.config/regolith3/ilia.css` e capturando o ilia apps
  (`490x460`, cantos arredondados, borda inferior `#73B8FF`); via `i3-msg exec` o ilia
  abriu com o CSS do symlink. Observação: o `super+F12` não gerou evento no `xdotool`
  durante o teste (validação pelo comando); a tecla física fica para o Dalton conferir.
  Se trocar o look, o destaque do CSS do ilia fica fixo em `#73B8FF` (o rofi segue
  dinâmico pelo xrdb).

### 30ª rodada (2026-12-16: super menu hierárquico no `super+space`)

- **Pedido do Dalton**: menu hierárquico no rofi, na mesma janela/campo, com Áudio e
  Bluetooth (e espaço para Vídeo); `super+space` continua abrindo o picker de janelas.
- **`super+space`** (`rofi-launcher.sh windows`): `-modes "window,menu:$HOME/.i3/scripts/super-menu/menu.sh"`
  `-show window -kb-mode-next "Control+Tab,greater"` — digitar `>` (ou `Ctrl+Tab`)
  troca para o modo `menu` na MESMA janela/campo (tema `listpick-wide.rasi`:
  placeholder “Filtrar…”, `lines: 11`, `fixed-height: false`).
- **`i3/scripts/super-menu/` (novo)**:
  - `menu.sh`: entrypoint/dispatcher do modo `menu` — raiz (Áudio, Bluetooth, Vídeo;
    Emoji entrou na 31ª) e tela `Vídeo` (`Monitores (em breve)`, `nonselectable`);
    delega `audio:*`/`bt:*` (e `emoji:*` na 31ª) via `ROFI_INFO`; `ROFI_RETV=10`
    (`Ctrl+Backspace`) sobe um nível usando o estado em `ROFI_DATA`.
  - `audio.sh`: Saída/Entrada listam `pactl -f json list sinks/sources` (esconde
    `.monitor`; `●` na cor do look no default; selecionar troca o default e move
    streams/source-outputs); `Volume da saída/entrada: NN%` abre `Aumentar 5%` /
    `Diminuir 5%` (`keep-selection: true` para repetir Enter) e `Mudo` dentro de cada
    volume (ícone de estado); o parse do volume pega o primeiro canal de `.volume`
    (`to_entries[0]`) para funcionar também no canal `mono` da fonte do fone BT
    EDIFIER (94%).
  - `bluetooth.sh`: menu principal só lista os dispositivos (Power/Scan/Pairable/
    Discoverable comentados), cada um com 3 ícones de estado em 14pt (Connected
    `󰂱`/`󰂲`, Paired `󰌷`/`󰌸`, Trusted `󰌾`/`󰌿`); o submenu do device mostra
    Connected/Paired/Trusted com as ações (comandos comentados; sem Exit/Voltar).
- **Títulos/breadcrumbs**: toda tela manda `\0message` em Pango
  (`<span foreground="#CACACA">`, cor via `xrescat polybar.foreground`): `Menu`,
  `Menu > Audio`, `Menu > Audio > Saída`/`Entrada`,
  `Menu > Audio > Volume da saída/entrada · Volume atual: NN%`, `Menu > Bluetooth`,
  `Menu > Bluetooth > <dispositivo>` e `Menu > Vídeo`. O `message` foi para o
  `mainbox` do `listpick.rasi`.
- **Navegação sem `Voltar`**: o `Voltar` e os divisores `---------` foram removidos de
  todos os menus; `Ctrl+Backspace` (`kb-custom-1: "Control+BackSpace"` no
  `config.rasi`; `kb-remove-word-back` só `Control+Alt+h`; `Ctrl+w` continua limpando
  a linha) sobe um nível com `use-hot-keys` + `\0data` (`root`, `video`, `audio:menu`,
  `audio:out`, `audio:in`, `audio:vol-out`, `audio:vol-in`, `bt:menu`,
  `bt:dev:<mac>`); `Esc` fecha e na raiz é no-op. Voltar de volume/Saída/Entrada
  destaca a opção de origem via `keep-selection: true` + `new-selection: <índice>`
  (o `keep-selection` é sticky no modo do rofi — `menu_audio` sempre reenvia o
  índice: Saída 0, Entrada 1, Volume da saída 2, Volume da entrada 3; menus
  não-áudio resetam `keep-selection: false`).
- **Validado no rofi real**: screenshots de raiz, Áudio, Saída/Entrada, volumes e
  device BT; `Ctrl+Backspace` de volume → Audio com a opção destacada → raiz;
  device → Bluetooth; filtro por digitação (`ent` + Enter) segue funcionando;
  `sh -n` ok. Commit `176585d feat(rofi): super menu hierárquico no super+space`
  (push feito).

### 31ª rodada (2026-12-17: submenu Emoji + atalho `super+shift+;`)

- **Feito pelo Dalton na outra máquina e já no `origin/master`**
  (`d697877 feat(rofi): submenu de emojis com atalho super+shift+;`; pull feito
  aqui em 17/12).
- **`i3/scripts/super-menu/emoji.sh`** (modo script): lista emojis dos dicionários
  do IBus (`emoji-pt.dict`/`emoji-en.dict`, lidos com `python3-gi`/IBus) +
  shortcodes (`emoji-shortcodes.tsv`, 1903 linhas de `iamcal/emoji-data`).
  `emoji-data.py` gera o cache `~/.cache/super-menu/emoji.tsv` (refeito se
  dicionários/script/shortcodes mudarem). Linha visível `emoji  descrição  :shortcode`
  (descrição pt-BR); a busca casa descrição/categoria/anotações pt+en, versão sem
  acento e todos os shortcodes (`:tada` acha 🎉). Selecionar copia o emoji
  (`xclip -selection clipboard`) e fecha.
- **No super menu**: item `Emoji` na raiz (`emoji:menu`, dispatch no `menu.sh`),
  título `Menu > Emoji`, `data=emoji:menu`, `Ctrl+Backspace` volta à raiz.
- **Atalho direto**: `super+shift+semicolon` → `rofi-launcher.sh emoji` (rofi
  `-modi "emoji:.../emoji.sh"`, mesmo `listpick-wide.rasi` + `ac` do look);
  binding em `80_keybindings.conf`.

### 32ª rodada (2026-12-18: submenu Wifi no super menu)

- **Pedido do Dalton**: mais um submenu no menu (chamado de "powermenu" no pedido;
  colocado no **super menu**, onde ficam os submenus) — `Wifi`, para listar e conectar
  em novas redes.
- **`i3/scripts/super-menu/wifi.sh`** (modo script): lista as redes visíveis via
  `nmcli -t` (NetworkManager), deduplicando por SSID (fica o AP de maior sinal; em uso
  primeiro, depois maior sinal) e mostrando `●` na cor do look para a rede conectada,
  `(sinal%)` e `󰌾` para redes com segurança. O terse do `nmcli` escapa `:`/`\` com
  `\` — o awk do helper faz o split respeitando o escape; o SSID viaja no `ROFI_INFO`
  em base64 (`wifi:net:<aberta|segura>:<b64>`).
  - **Rescan/cache (causa da lentidão intermitente, corrigida em 18/12)**: o
    `nmcli device wifi list` **sem flag** faz `--rescan auto`: garante lista com no
    máximo 30 s e, quando o cache venceu, **dispara e espera o scan** (~7 s). Era por
    isso que a abertura demorava "vez ou outra". Fix: `device wifi list --rescan no`
    no `lista_redes` (lê o cache do NetworkManager na hora, ~0,2 s no total) + o
    `nmcli device wifi rescan` assíncrono disparado ao abrir para a próxima abertura
    vir fresca. Não há TTL nosso: o cache é do NetworkManager, atualizado pelo scan
    periódico dele e pelo rescan pedido a cada abertura; abrir logo após o boot pode
    pegar a varredura inicial ainda incompleta, mas a abertura em si não demora.
  - **Ícones**: além do cadeado `󰌾` nas redes com segurança, a chave `󰌆` (md-key) marca as
    redes que já têm perfil/senha salva no NetworkManager (`lista_ssids_salvos` via
    `nmcli connection show` + `802-11-wireless.ssid`).
  - **Conectar**: rede aberta → `nmcli device wifi connect SSID` direto e o menu
    redesenha; rede já salva → `nmcli connection up <perfil>` pelo SSID (achado com
    `nmcli -g 802-11-wireless.ssid connection show`); se falhar e for segura, pede a
    senha e atualiza o perfil (`connection modify wifi-sec.psk` + `connection up`).
    Rede nova com segurança → fecha o menu e abre um **rofi `-dmenu -password`**
    (`listpick.rasi` + `ac` do look, placeholder "Digite a senha…", prompt
    `Senha de <SSID>`) numa subshell em background (sleep 0.2 para o rofi pai fechar);
    ao confirmar, `nmcli device wifi connect SSID password …` e notifica sucesso/falha
    via `notify-send` (`-a Wifi -i network-wireless`). Selecionar a rede já conectada
    só redesenha (não derruba a conexão).
  - **`-theme-str` com vários blocos precisa de newline entre eles**: sem newline o
    parser do rofi engole os blocos seguintes como valor do último campo (o
    placeholder virou `"Digite a senha…"; } textbox-prompt-colon { str: ""`); com
    newline o `-dump-theme` resolve cada um (`entry.placeholder`, `str=""`, `ac`).
- **No super menu**: item `  Wifi` na raiz entre Bluetooth e Emoji (`wifi:menu`,
  dispatch no `menu.sh`), título `Menu > Wifi`; `Ctrl+Backspace` volta à raiz.
  - **Voltar destaca a origem**: a raiz repete o índice do domínio de origem
    (`volta`: Áudio 0, Bluetooth 1, Wifi 2, Emoji 3, Vídeo 4) via
    `keep-selection: true` + `new-selection`. Pegadinhas do rofi 2.0.0 achadas no
    teste: `keep-selection: true` precisa estar já na **primeira** resposta do modo
    (`false` depois nunca vira `true`; por isso todos os submenus agora mandam
    `true` e resetam com `new-selection: 0`), e `new-selection: N` só vale se `N`
    couber na lista **anterior** (com menos de 3 redes o índice 2 não cabe). O
    `data` do Wifi carrega a contagem (`wifi:menu:<n>`); com `n < 3` a raiz rotaciona
    o Wifi para o primeiro lugar (`volta_rotaciona=1`), e o Vídeo (submenu de 1 linha)
    sempre rotaciona. Validado por screenshot por setas (sem filtro) e no fallback
    com `nmcli` falso de 2 redes; Emoji também confere.
- **Validado no rofi real (X11)**: caminho completo `super+space` → `>` → `wifi` →
  Wifi → lista (Manolo com `●` azul, cadeado e `%`; deduplicado); `Ctrl+Backspace`
  volta à raiz; selecionar rede nova segura (CasadoLeo) fecha o menu e abre o
  prompt de senha com o tema certo (digitado aparece como `***`; Escape cancela sem
  conectar); `sh -n` ok; fluxo simulado com `nmcli`/`rofi` falsos cobrindo rede nova
  (senha), rede aberta (direta), rede salva (up) e rede salva falhando (pede senha e
  atualiza PSK).
- **Validado no uso real pelo Dalton (18/12)**: conexão em rede nova com senha
  correta funcionou (notificação de sucesso); com senha errada, o **prompt do GNOME**
  (secret agent do NetworkManager/nm-applet) abriu outra caixa para tentar de novo e,
  ao cancelar, voltou para a rede anterior (`Manolo`). Comportamento aprovado.

### 33ª rodada (2026-12-18: fontes untracked fora e terminal em FiraMono)

- **Estado no dotfiles:** `fonts/` é o alvo do symlink `~/.fonts`; o repo versiona só
  `fonts/Input.ttf` e `fonts/nerdfonts-firamono-regular.otf` (Nerd Fonts v3.5.1). A
  máquina pessoal tinha **29 arquivos untracked** de Nerd Fonts v3.4.0
  (`FiraCodeNerdFont*`, `FiraMonoNerdFont*` + `LICENSE`/`README.md`), sobra de setup
  antigo; `__pycache__/app.cpython-314.pyc` era lixo de um `app.py` extinto.
- **Achados:** (1) o `xfce4-terminal` usa o **xfconf** (`font-name = FiraCode Nerd
  Font 12`), não o `term/terminalrc` (que já dizia `FiraMono Nerd Font 12`); (2) o
  `fc-match FiraMono Nerd Font` resolvia para o `FiraMonoNerdFont-Regular.otf` untracked
  (v3.4.0), não para o versionado v3.5.1; (3) o versionado cobre todos os glifos usados
  (inventário PUA: 0 faltando) e só existe peso Regular (Bold/Medium não são usados nos
  configs); (4) `FiraMonoNerdFontMono/Propo` e `FiraCodeNerdFontMono/Propo` não eram
  referenciadas em config nenhum (só cache do BambuStudio/tags antigas do GIMP).
- **Feito na máquina pessoal:** `xfconf-query -c xfce4-terminal -p /font-name -s
  "FiraMono Nerd Font 12"`; os 29 untracked de `fonts/` foram **movidos para backup no
  /tmp** (`/tmp/opencode/fonts-untracked-2026-12-18/`, com `MANIFEST.txt` e
  `RESTAURAR.txt`; /tmp limpa no boot); `__pycache__` removido; `fc-cache -f ~/.fonts`;
  `fc-match` passou a resolver para `~/.fonts/nerdfonts-firamono-regular.otf`;
  polybar recarregada (`~/.i3/scripts/i3-polybar-reload.sh`, 1 instância, ícones ok);
  terminal **novo** (processo separado, `--disable-server`) renderizou FiraMono e os
  glifos de teste (`󰌾 󰌆 󰖩 󰃠 󰐫`). O terminal **antigo** ficou com caixinhas pela reescrita
  do cache do fontconfig (mesma armadilha da 16ª rodada) — precisa fechar e reabrir.
  Working tree do dotfiles ficou limpo.
- **Para repetir na máquina do trabalho (mesmos comandos):**

  ```sh
  cd ~/.dotfiles

  # 1) anotar a fonte atual do terminal (para rollback) e ver o que é untracked
  xfconf-query -c xfce4-terminal -p /font-name
  git ls-files --others --exclude-standard fonts/

  # 2) mover as fontes untracked para o /tmp (em vez de apagar direto; some no boot)
  B=/tmp/opencode/fonts-untracked-$(date +%F)
  mkdir -p "$B/fonts"
  git ls-files --others --exclude-standard -z fonts/ |
    while IFS= read -r -d '' f; do
      mkdir -p "$B/$(dirname "$f")"
      mv "$f" "$B/$f"
    done

  # 3) terminal no xfconf (o xfce4-terminal lê xfconf, não o term/terminalrc)
  xfconf-query -c xfce4-terminal -p /font-name -s "FiraMono Nerd Font 12"

  # 4) regerar cache e conferir a resolução (esperado o arquivo versionado)
  fc-cache -f ~/.fonts
  fc-match 'FiraMono Nerd Font'   # -> ~/.fonts/nerdfonts-firamono-regular.otf

  # 5) recarregar a polybar e FECHAR/REABRIR o terminal (o cache reescrito
  #    deixa o app antigo com caixinhas)
  ~/.i3/scripts/i3-polybar-reload.sh
  ```

  - Antes do passo 2, `rm -rf __pycache__` se existir.
  - Para voltar atrás: devolver `$B/fonts/*` para `~/.dotfiles/fonts/`, pôr o
    xfconf de volta na fonte anotada no passo 1 (`FiraCode Nerd Font 12` na
    máquina pessoal), `fc-cache -f ~/.fonts` e reabrir terminal/polybar.
  - Se `git ls-files --others --exclude-standard fonts/` vier vazio na máquina do
    trabalho, os passos 1–2 são no-op (só o xfconf + cache).
  - **Máquina do trabalho (18/12): nada a ajustar.** `git ls-files --others
    --exclude-standard fonts/` vazio (só os 2 versionados), `xfconf` do terminal **já**
    em `FiraMono Nerd Font 12` (alinhado ao `terminalrc`), polybar `font-0` em
    `FiraMono Nerd Font` e `font-1` em `Input` (versionado), rofi e ilia idem;
    `fc-match 'FiraMono Nerd Font'` → `~/.fonts/nerdfonts-firamono-regular.otf`.
    Rodados `fc-cache -f ~/.fonts` + `i3-polybar-reload.sh` (polybar 1, sessão ok) —
    sem mudança de config (o `FiraCode` no xfconf era só da máquina pessoal).

### 34ª rodada (2026-12-24: tela preta no login X11 — xbrlapi pendurado no `::1`)

**Sintoma (24/12, máquina do trabalho):** depois do boot, o login nas sessões X11 (Regolith e
i3 "with debug log") ficava em **tela preta** (o Xorg sobe, nada carrega); o GNOME Wayland
funcionava.

**Diagnóstico:** o Xorg sobe igual aos boots que funcionaram (eDP-1 connected, HDMI-1
disconnected, VT2) e o `/etc/gdm3/Xsession` roda os scripts do `Xsession.d` até o
`90x11-common_ssh-agent` — e para; nenhum `gnome-session` / `regolith-x11.service` / `i3` no
journal. Reprodução no Xephyr com trace (`BASH_XTRACEFD`) mostrou a parada em
`/etc/X11/Xsession.d/90xbrlapi` → `/bin/xbrlapi` em foreground (o script roda o `xbrlapi`
antes do `exec $STARTUP`): ele tenta o daemon BrlAPI (unix ENOENT, IPv4 4101 refused) e
**pendura no `[::1]:4101`** — o `lo` está sem `::1` (`/etc/sysctl.d/99-disable-ipv6.conf`:
`lo.disable_ipv6=1`) e o NetworkManager reabilita o IPv6 na wifi
(`wlp0s20f3.disable_ipv6=0`, global `2804:…`). Sem IPv6 na wifi o connect falha rápido e o
Xsession segue — o boot das 09:38 funcionou porque o login foi **antes** da wifi subir; os
das 18:09/18:12 travaram porque o IPv6 global já estava ativo. O `i3` e o
`regolith-session-x11` (testados no Xephyr) e os pacotes do regolith (`dpkg -V`) estão OK; o
monitor LG (HDMI-A-1) também está disconnected desde manhã (não era a causa).

**Correção:** `sudo apt-get purge xbrlapi` (o `remove` deixava o conffile
`/etc/X11/Xsession.d/90xbrlapi`; o `purge` tira) + **pin negativo**
`/etc/apt/preferences.d/no-xbrlapi` (`Package: xbrlapi` / `Pin: release *` /
`Pin-Priority: -1`, com o porquê comentado). Verificado: `apt-cache policy xbrlapi` →
`Installed: (none)`, `Candidate: (none)`; `apt-get -s install xbrlapi` → "no installation
candidate"; `apt-get -s install --reinstall orca` não puxa. O pacote veio em 18/06/2026 como
dependência automática do `ubuntu-desktop` (`orca` Recommends `xbrlapi`). O IPv6 do perfil
da rede fica desligado (e deve ficar). Conhecimento:
`conhecimento/xbrlapi-pendura-xsession-ipv6.md`; ideia de post:
`ideias/blogpost-tela-preta-login-x11-xbrlapi.md`.

## Armadilhas do debug da sessão X11 (14/12)

O "debug FEROCIOUS" (10ª–15ª rodadas) deixou armadilhas que **não são óbvias** e custaram tempo. O
detalhe está nas rodadas; aqui fica a lista curta (o runbook §9 é a versão "como reproduzir"):

1. **A unit da sessão é `Type=notify` + `NotifyAccess=all`** → **qualquer** processo do cgroup da
   sessão que mande `STOPPING=1` pelo `NOTIFY_SOCKET` faz o systemd **encerrar a sessão inteira**
   (com `Restart=always`, vira laço de ~6 s).
2. **O `systemctl` manda `STOPPING=1` + `EXIT_STATUS=%i` em TODA invocação** (é um cliente curto do
   systemd). Um `systemctl is-active …` dentro de um script que o i3 sobe no startup derruba a
   sessão — foi o `bt-device-status.sh` chamando `systemctl is-active bluetooth.service`.
3. **O i3 limpa o `NOTIFY_SOCKET` do próprio ambiente DEPOIS dos `exec`/`exec_always` iniciais.**
   Só quem sobe na **janela de startup** herda a variável. Rodar o mesmo comando à mão, minutos
   depois, **não** derruba nada — é o que faz o diagnóstico parecer mentira.
4. **Não é tempo, é cgroup.** A polybar rodada à mão no terminal fica num **scope próprio**
   (`systemd-run --scope`, o atalho do `wm.program.terminal`), **fora** do cgroup da sessão → sem
   `NOTIFY_SOCKET`. As guardas de 10 s e 60 s eram **pista falsa**.
5. **`NotifyAccess=main`** foi testado e **rejeitado** (o systemd falha a unit com
   `Result=protocol`); `UnsetEnvironment=NOTIFY_SOCKET` na unit **quebraria** o `Type=notify`.
6. **O loop do `pinentry` não era o módulo de GPG da barra** (o `gpg -k` **não toca o cartão** —
   medido). Era o **`checker` do LazyVim** (fetch dos 56 plugins no startup) + o **`insteadOf`** do
   git (todo GitHub HTTPS → SSH) + a única chave SSH **no cartão** → dezenas de PINs concorrentes,
   um cancelando o outro (`IPC call has been cancelled`).
7. **Contraste que separa bug de uso:** um prompt cancelado **à mão** não gera loop (4 prompts / 6
   cancelamentos e a sessão segue); o loop tinha **28 / 58 em um minuto**.
8. **Há três agentes SSH** na sessão (`gpg-agent`, gnome-keyring e `gcr-ssh-agent`) → o
   `SSH_AUTH_SOCK` varia conforme de onde o processo nasceu (ideia registrada:
   `ideias/ssh-agents-do-chaveiro.md`).
9. **Probe que acende o cartão:** `ssh-add -l` e `gpg-connect-agent 'KEYINFO --list'` **pedem PIN**
   com a cache fria — evitar em diagnóstico.

## Armadilha da tela preta no login X11 (24/12)

- **Sintoma:** login em sessão X11 (Regolith/i3) = tela preta com o Xorg vivo (nada carrega);
  Wayland funciona.
- **Causa:** `/etc/X11/Xsession.d/90xbrlapi` (pacote `xbrlapi`, do `ubuntu-desktop`/`orca`)
  roda `/bin/xbrlapi` em foreground antes do `exec $STARTUP` (`99x11-common_start`); o
  `xbrlapi` pendura no connect `[::1]:4101` porque o `lo` está sem `::1`
  (`/etc/sysctl.d/99-disable-ipv6.conf`: `lo.disable_ipv6=1`) e o IPv6 está ativo na wifi
  (`wlp0s20f3.disable_ipv6=0`). Sem IPv6 na wifi o connect falha rápido e a sessão sobe —
  por isso o bug é intermitente.
- **Fix:** `sudo apt-get purge xbrlapi` (o `remove` deixa o conffile `90xbrlapi`) + pin
  negativo `/etc/apt/preferences.d/no-xbrlapi` (`Pin-Priority: -1`).
- **Detalhe/receita:** `conhecimento/xbrlapi-pendura-xsession-ipv6.md`; ideia de post:
  `ideias/blogpost-tela-preta-login-x11-xbrlapi.md`; runbook §9.

## Passo atual
**24/12/2026 — tela preta no login X11 resolvida** (34ª rodada): `xbrlapi` removido com
`purge` + pin negativo; o login X11 (Regolith/i3) volta mesmo com IPv6 ativo — ver a 34ª
rodada e `conhecimento/xbrlapi-pendura-xsession-ipv6.md`.
**Setup fechado nas duas máquinas** e 32ª rodada commitada + **push feito**
(`bab110a feat(rofi): submenu Wifi no super menu` + docs de memória); working tree
limpo, só os untracked antigos de `fonts/` e `__pycache__/`.
**Máquina do trabalho** (24.04, `noble v3.5`): sessão X11 estável (o laço era o `STOPPING=1`
do `systemctl` pelo `NOTIFY_SOCKET` — `unset NOTIFY_SOCKET` no `i3-polybar-reload.sh`),
`falcon-sensor` e cliente Netskope de pé, **12 looks** (ativo **ayu-dark**), módulo do
Netskope, ícone do wired e reboot de 15/12 validado; a **Bambu entrou no ar**
(`mosquitto-clients`, `printer.env` + `bbl-ca.pem`) e o cartão ganhou **retentativa** para
a conexão MQTT recusada (~1 em 10; `dd9d0e2`). **Máquina pessoal** (26.04, 3.5): recebeu o
pull (`62734d6`..`29cf1b7`, 22 commits; depois `dd9d0e2`..`e89bd58`, 4) em 2026-12-15 —
`fc-cache -f ~/.fonts`, link legado `~/.Xresources` removido, **10 looks** instalados (12 no
total) e `regolith-look refresh` aplicado (look **ayu-dark**, underline `#73B8FF`,
wallpaper/lockscreen no gsettings, GTK `Ayu-Dark`, ícones `Arc`, `wm.binding.reboot: F34`,
polybar recarregada); BT conferido (mouse 85%/teclado 100%/headset desconectado), Netskope
calado (não existe aqui). Fechados antes: terminal, barra dupla, `$mod+v`, `mic-volume`
(`pactl`), notificações (`xfce4-notifyd`), screenshot (`flameshot`), launchers rofi, browser
(`super+Shift+Return`), glifos da polybar (fonte v3), interfaces de rede por env, atalho de
layout (`super+m`), `super+v`, system tray desligada, carregando do mouse, Bambu e
workspaces livres (`super+comma`/`shift`/`alt`).
**16/12**: o **resize mode voltou para o "r"** — `super+shift+r` (`wm.binding.resize_mode:
Shift+r`), com o "Refresh Session" indo para `super+alt+r` e o `super+e` (`rofi -show run`,
binários do PATH) removido; validado na sessão pelo evento de `mode` do i3 (22ª rodada). No
mesmo dia, o **`Print` do flameshot** (o grab do `gnome-flashback-media-keys`) e as **fontes
não versionadas da máquina pessoal** — resolvidas pelo Dalton. Na **máquina pessoal** (16/12),
a 22ª rodada também foi aplicada e validada: `xrdb` com `Shift+r`/`Mod1+r`, `gsettings` do
`Print` zerado + daemon reiniciado, `super+shift+r` → `Resize Mode`, `super+e` sem bind,
`Print` → flameshot e `super+alt+r` → refresh. Nova **23ª rodada** (16/12): o **picom sai do
dotfiles** — decisão do Dalton de ficar com o `picom.conf` do look; removidos `picom/`, o
link do `install.conf.yaml` e o symlink `~/.config/picom` (máquina pessoal); o picom segue
rodando com `/usr/share/regolith-look/ayu-dark/picom.conf`. **24ª rodada (16/12)**: módulo `brightness` na polybar (some com a tampa fechada;
`󰃠 NN%` com a tampa aberta; scroll ±10%, `logind SetBrightness`) — implementado e
validado com a tampa aberta (renderização + scroll, 90% → 80% → 100% → 80%, restaurado 90%). **25ª rodada (16/12)**: staleness do módulo da Bambu — 20 s sem relatório
(há `BAMBU_STALE_SECS`) limpa o módulo e o próximo relatório o traz de volta; testado
com MQTT falso e com a impressora real. **26ª rodada (16/12)**: a linha de baixo do powermenu segue o look
(`xrescat wm.client.focused.color.border` → `-theme-str ac`; `#73B8FF` no ayu-dark;
fallback `#fba922`). **27ª rodada (16/12)**: `super+space` (janelas) e `super+r` (apps)
seguem o mesmo `ac` via `rofi-launcher.sh` (modos `windows`/`apps`). **28ª rodada (16/12)**: polish visual das duas janelas
(`powermenu.rasi` novo e `listpick-wide.rasi`: cantos/paddings, listas compactas com
`fixed-height: false`, largura 320/800, placeholder e destaque `ac` no selecionado). **29ª rodada (16/12)**: `askpass` removido (sem uso), rofi base
(`listpick.rasi`/`colors.rasi`) e `rofi-bluetooth.sh` no mesmo estilo, e ilia
estilizado por override (`ilia.stylesheet` → `i3/regolith/ilia.css`; GTK opaco, sem
transparência real). **30ª rodada (16/12)**: super menu hierárquico no `super+space` —
`>`/`Ctrl+Tab` alterna do picker de janelas para o modo `menu` na mesma janela
(`i3/scripts/super-menu/{menu,audio,bluetooth}.sh`); Áudio (Saída/Entrada, volumes ±5%,
mudo, parse `mono` do BT), Bluetooth (dispositivos + 3 ícones de estado, submenu do
device), títulos/breadcrumbs no `message`, `Voltar` removido de todos os menus e
`Ctrl+Backspace` (`kb-custom-1`) sobe um nível via `ROFI_DATA`; commit `176585d` (push
feito). **31ª rodada (17/12)**: submenu Emoji no super menu + atalho
`super+shift+semicolon` (`rofi-launcher.sh emoji`), dicionários do IBus + shortcodes,
cache em `~/.cache/super-menu/emoji.tsv` e cópia via `xclip`; commit `d697877` (push
feito; feito na outra máquina e baixado por pull aqui). **32ª rodada (18/12)**: submenu
Wifi no super menu (`i3/scripts/super-menu/wifi.sh` + item no `menu.sh`): lista via
`nmcli` (dedup por SSID, sinal, cadeado, `●` no conectado, rescan async), conecta rede
aberta/salva direto e rede nova segura via rofi `-dmenu -password` + notificação;
validado no rofi real, com `nmcli`/`rofi` falsos e no uso real (18/12): conexão com
senha certa → notificação de sucesso; senha errada → prompt do GNOME permite nova
tentativa; cancelar volta à rede anterior. Um rescan síncrono bloqueava ~7 s "vez ou
outra" porque `nmcli device wifi list` default faz `--rescan auto` quando o cache
passa de 30 s — corrigido com `--rescan no` (abertura ~0,2 s, medido após 35 s de
cache). Segundo ícone: chave `󰌆` nas redes com perfil/senha salva. Voltar destaca a
origem (`keep-selection`/`new-selection`; pegadinhas do rofi 2.0.0 e fallback de
rotação com <3 redes). **Commit `bab110a`; push feito.**

## Próximo passo
1. **Validar na máquina do trabalho**: `git pull --ff-only origin master` + logout/login
   (aplica 23ª–29ª + super menu + Emoji; opcional apagar o symlink órfão
   `~/.config/picom/picom.conf`). Depois de validar o Bluetooth novo no super menu,
   liberar o `super+shift+b` antigo (`rofi-bluetooth.sh`) e decidir remover binding/script.
2. **Super menu**: revisão de arquitetura/ajustes sugeridos pelo Dalton (ia ler o código
   no editor) — pontos a olhar (anotados em 18/12, **não fazer agora**): possibilidade
   de escrever **testes unitários** dos helpers (`super-menu/*.sh`). Documentar no
   runbook `regolith-install-quicknotes.md` (o plano/current entraram em dia em 17/12;
   32ª rodada em `bab110a`).
3. **Wifi**: validado no uso real em 18/12 (senha certa e errada; cancelar volta à
   rede anterior) e commitado (`bab110a`). Falta decidir se entra um atalho direto
   (`super+...`) como o Emoji.
4. **Fases 2 de Áudio** (Perfis, Aplicativos/streams por app, ícones nos ±5%) e novos
   domínios do super menu.
5. **Polybar**: se aparecer mais algum ponto, a rotina é a das 3ª/4ª rodadas; o
   `i3/scripts/setxkbmap.sh` saiu no `e79a4e4` e o `apt-updates` está zerado.

## Handoff

O runbook de instalação/handoff é o **`regolith-install-quicknotes.md`** na raiz do
dotfiles (versionado junto): ele descreve como a máquina é montada, as decisões que não
são default do Regolith e as armadilhas. **Este plano é a fonte da verdade** do estado
do projeto; o runbook é a vista "como reproduzir em outra máquina". Mudança de setup
entra primeiro aqui e depois é refletida lá.

## Links
- Instalação: https://regolith-desktop.com/docs/using-regolith/install/
- Upgrade 26.04: https://regolith-desktop.com/docs/howtos/upgrade-ubuntu-to-26-04/
- 3.5 release notes: https://regolith-desktop.com/docs/reference/releases/regolith-3.5-release-notes/
- Customizar i3: https://regolith-desktop.com/docs/howtos/customize-i3-configuration/
