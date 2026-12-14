---
name: regolith-i3-no-ubuntu
description: Regolith (i3) no Ubuntu 26.04 (X11) e o handoff para a máquina do trabalho (24.04, 3.5 instalado em 2026-12-14): ajustes do desktop, da polybar e do teclado.
type: plan
cards: []
repos: [dotfiles]
tags: [regolith, i3, desktop, ubuntu, dotfiles]
updated: 2026-12-14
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
  → **Valem os valores do `/etc`, não os do dotfiles.**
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

## Passo atual
Regolith 3.5 rodando (sessão X11), `origin/master` = `12e73c7` (o módulo do GitHub
Status foi comitado e enviado em `e1e634b`/`7c5094e`; a 8ª rodada da máquina do
trabalho e a **implementação dos nomes de BT** — lib + script + clique +
config/runbook — foram comitadas e empurradas em `67226ae`..`12e73c7`). Fechados:
terminal, barra dupla (pacote removido), `$mod+v`, `mic-volume` (`pactl`),
notificações (`xfce4-notifyd`), screenshot (`flameshot`), launchers rofi, browser
(`super+Shift+Return`), ícones da polybar (0 glifos descartados), interfaces de rede
por env, atalho de layout (`super+m`), `super+v` liberado, system tray desligada
(solaar sem autostart), o sinal de carregando no mouse, o módulo da Bambu e os
atalhos de workspace livre (`super+comma`/`shift`/`alt`).

Na **máquina do trabalho** (24.04) o 3.5 foi instalado e verificado em 2026-12-14
(8ª rodada): falta só o logout para a sessão X11 e o checklist do §10.

## Próximo passo
1. **Nomes de BT por máquina**: **fechado** — implementado, comitado e empurrado
   (`67226ae`..`12e73c7`); na máquina do trabalho a conferência dos devices foi
   **feita** (os três casam com os defaults → **nada** a preencher em `bt.*`).
   Falta só o **clique real** na sessão X11.
2. **Picom**: confirmar as descobertas da 9ª rodada — o `picom.conf` do dotfiles
   **não** é lido pelo Regolith 3.5 (vale o `/etc`) — e decidir entre (a) link em
   `~/.config/regolith3/picom/config`, (b) a chave
   `regolith.compositor.picom.config` no `Xresources.d/machine` ou (c) adotar o
   `/etc`. Confirmar na sessão com `pgrep -a picom`.
3. **Brilho**: só dá para validar com a tampa aberta (o `intel_backlight` estava em 0
   com ela fechada); `xbacklight` instalado, senão ver `brightnessctl`.
4. **Polybar**: o Dalton abriu uma lista de pontos em 2026-12-10 e ela foi sendo
   resolvida item a item — se aparecer mais algum, é a mesma rotina (ver 3ª/4ª rodada).
5. **Bambu — staleness**: se a impressora cair no meio da impressão, o
   `mosquitto_sub` morre, a polybar reinicia o script e o módulo fica com o **último
   texto**. Dar validade ao dado: guardar o horário da última mensagem e limpar o módulo
   (só o ícone ou nada) depois de N segundos sem nada. O comportamento atual está
   documentado no runbook, §5.2.
6. Sem outra pendência de código aberta: o `i3/scripts/setxkbmap.sh` saiu no `e79a4e4`.
   O `apt-updates` está zerado (upgrade feito em 2026-12-13) e a contagem agora limpa.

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
