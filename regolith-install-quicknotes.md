# Regolith 3.5 (X11) — runbook de instalação

Documento de **handoff**: o que fazer numa máquina nova (Ubuntu 26.04) para chegar
no mesmo setup que roda hoje nesta máquina. A ideia é que um agente consiga seguir
isto sem redescobrir as armadilhas — os ajustes finos já estão versionados no
dotfiles, então aqui só está o que **não** vem de graça do repositório.

Referência de estado: `regolith-desktop 4.11.0`, `regolith-session-flashback 1.3.1`,
`regolith-look-dracula 0.11.0`, `i3-wm 4.25.1`, Ubuntu 26.04 (resolute).

## Decisões deste setup (não são defaults do Regolith)

| item | escolha | por quê |
|---|---|---|
| sessão | **X11** (`regolith-x11.desktop` / flashback) | Nvidia 940MX + i915; Sway ficou de fora |
| look | **dracula** | `regolith.look.path` no `i3/regolith/Xresources` |
| barra | **polybar do dotfiles** | a barra do Regolith (i3bar/i3xrocks) foi **removida** |
| terminal | `xfce4-terminal` | o default (`x-terminal-emulator` → ptyxis) sai na hora |
| browser | `chromium` (snap) | `super+Shift+Return` |
| notificações | `xfce4-notifyd` | dunst fica instalado, mas nunca sobe |
| screenshot | `flameshot gui` no `Print` | a UI do GNOME Shell não existe nesta sessão |
| launchers | rofi | `super+space` janelas, `super+r` apps, `super+e` PATH, `super+p` powermenu |
| teclado | layouts do **gsettings** | `super+m` cicla; não usar `setxkbmap` |
| foco | `focused_inactive` com a cor da `unfocused` | o dracula pinta as duas de roxo; a janela que perdeu o foco parecia focada (ver armadilha abaixo) |

## 1. Repositório do Regolith

Siga a instalação oficial (https://regolith-desktop.com/docs/using-regolith/install/)
para a release **3.5** — no 26.04 a suite é `resolute`. Como fica o arquivo:

```
# /etc/apt/sources.list.d/regolith.sources
Types: deb
URIs: https://archive.regolith-desktop.com/ubuntu/stable
Suites: resolute
Components: v3.5
Architectures: amd64
Signed-By: /usr/share/keyrings/regolith-archive-keyring.gpg
```

Depois: `sudo apt update`.

## 2. Pacotes

```
sudo apt install regolith-desktop regolith-session-flashback regolith-look-dracula
```

**Remover a barra do Regolith** (senão ela aparece junto com a polybar):

```
sudo apt remove regolith-i3-i3xrocks
```

É só um `Recommends` do `regolith-session-flashback`/`regolith-i3-root-config`;
a simulação mostra 1 pacote, sem cascata. Sem ele: não existe o bloco `bar {}`,
não sobe i3bar e **some o `super+i`** (esse atalho só alterna `dock` ↔ `hide` e
reabria o problema da barra dupla).

Utilitários que o dotfiles usa e o Regolith **não** traz:

```
sudo apt install polybar rofi xfce4-terminal xfce4-notifyd flameshot \
                 solaar pulseaudio-utils
sudo snap install chromium
```

- `pulseaudio-utils` é pelo `pactl` (o `mic-volume.sh` fala com o PipeWire por ele).
- `solaar` é a bateria do mouse Logitech (a polybar lê por ele).
- A fonte **FiraMono Nerd Font** precisa existir (`~/.fonts/FiraMonoNerdFont-*.otf`,
  versionada no dotfiles); sem ela a barra perde todos os ícones.

## 3. Dotfiles

```
git clone <dotfiles> ~/.dotfiles
pip install --user dotbot
cd ~/.dotfiles && dotbot -c install.conf.yaml
```

Isso cria, entre outros, `~/.config/regolith3 → ~/.dotfiles/i3/regolith`,
`~/.i3 → ~/.dotfiles/i3`, `~/.themes/xfce4-notifyd` e o override de D-Bus em
`~/.local/share/dbus-1/services/`.

## 4. Sessão

Logout → no GDM escolher **Regolith** (X11). Conferir depois do login:

```
echo $XDG_SESSION_DESKTOP        # regolith-x11 (ou similar)
pgrep -x i3                      # deve ter o i3
xrandr --query | grep primary
```

## 5. O que já vem pronto do dotfiles (não refazer na mão)

- `i3/regolith/Xresources`: look, terminal (`wm.program.terminal`), browser
  (`wm.program.browser`), resize mode em `super+u`, ilia apps em `super+F12`,
  `wm.bar.mode` como no-op documentado, `split_v` neutralizado e a **paleta da
  polybar** (chaves `polybar.*`, ver §5.1).
- `i3/regolith/i3/config.d/`: `80_keybindings.conf` (rofi, flameshot, `super+m`),
  `81_notifications.conf` (sem borda/foco para o popup), `99_polybar.conf`,
  `99_window.conf`.
- `i3/polybar/`: config e scripts. O `i3-polybar-reload.sh` descobre monitor e
  interfaces, **mata os módulos de longa duração** antes de subir a nova instância (ver
  §7) e tem `flock` para não rodar duas vezes ao mesmo tempo.
- `i3/scripts/`: `xkb-cycle.sh`, `split-status.sh`, `lock.sh`, `status-gpg-key-expire.sh` etc.
- `desktop/`: override D-Bus do `org.freedesktop.Notifications`, o tema do popup e
  `autostart/solaar.desktop` (anula o daemon do solaar).

## 5.1 A barra (polybar): decisões que não são óbvias

- **Paleta no Xresources.** As cores moram em `i3/regolith/Xresources` (`polybar.*`)
  e o `[colors]` do `i3/polybar/config` só referencia:
  `background = ${xrdb:polybar.background:#272727}`. O `battery-health.sh` lê as
  mesmas chaves com `xrescat`, porque a polybar **não** expande `${...}` dentro do
  `exec` (chega literal no `/bin/sh`). Trocar cor = `xrdb -merge
  ~/.config/regolith3/Xresources` + reload da polybar.
- **Listra de fundo**: `background-alt = ${colors.highlight}`, o mesmo tom do
  workspace focado (`module/i3 label-focused-background`). Ela alterna **só** na
  sequência de módulos que nunca fica vazia; os condicionais (`gpg-key-status`,
  `next-spacex-launch`, `battery-health`, `wired-network`) ficam na ponta esquerda
  **sem** `format-background`. Motivo: módulo vazio não desenha nada (nem fundo, nem
  margem), então entraria na conta da alternância e deixaria dois vizinhos da mesma
  cor.
- **System tray desligada** (`tray-position` comentado): os únicos clientes eram o
  `nm-applet` (rede) e o `solaar` (bateria do mouse) — ícones coloridos e redundantes
  com os módulos. O `nm-applet` segue rodando (é ele que dá os diálogos de senha do
  Wi-Fi); o daemon do solaar tem o autostart anulado (~100 MB a menos) e a bateria do
  mouse é lida sob demanda (`solaar show`, a cada 120 s).
- **Bateria + saúde**: `battery-health` fica à direita do `battery` com o mesmo
  `format-background`, então leem como um bloco só. A underline do script tem os
  **mesmos três estados** do `module/battery`: `polybar.ok` com a carga cheia,
  `polybar.foreground` descarregando e `polybar.alert` (**vermelho**) quando a carga
  está em `battery.low-at` ou abaixo — assim os dois blocos continuam sendo um só na
  faixa de "bateria baixa", sem precisar duplicar o limite.
- **Bateria baixa**: um único limite, `battery.low-at` no Xresources, alimenta as duas
  pontas — o `low-at` do `module/battery` (que troca para `format-low`, com a underline
  em `colors.alert`) e o `i3/scripts/battery-alert.sh`, que manda notificação pelo
  xfce4-notifyd e **repete a cada 5 min** enquanto a bateria seguir abaixo do limite e
  descarregando (o `notify-send` usa `-r 4242`, então a nova substitui a anterior em vez
  de empilhar). O script sobe no login pelo partial `85_battery_alert.conf`.
  Cada `format-*` do módulo precisa do seu `format-*-padding`: o `format-low` ficou sem
  e o bloco encolhia 27px (o ícone encostava no vizinho). Também repete os dois espaços
  do `format-discharging`, pra largura do bloco não mudar entre os estados.
- **Split da janela em foco**: `module/split-status` (custom/script com `tail = true`,
  em `modules-left` **antes** do `xwindow` — assim o ícone não anda quando o título da
  janela muda de tamanho) escuta o IPC do i3 (`window`/`binding`/`workspace`) e
  imprime o `layout` do container **pai** da janela focada — `splith` vira
  `md-view_column`, `splitv` vira `md-view_agenda`. O `binding` no subscribe é o que
  faz o `super+Backspace` (split toggle) atualizar: ele não muda a árvore, então não
  gera evento de `window`/`workspace`.
- **Espaçamento**: a polybar remove whitespace das **bordas** de um valor de config,
  então `format-connected = <ícone> ` não funciona — o espaço tem que ficar entre
  elementos (`<ícone> <label>`, com label vazio) ou vir da saída do script. Foi assim
  que os módulos de um glifo só (teclado, fone, wifi) ficaram com a mesma largura dos
  demais.

## 5.2 Status da impressora (Bambu Lab)

`module/bambu-status` tem três estados:

| impressora | na barra |
|---|---|
| imprimindo (`gcode_state = RUNNING`) | `🖨 <tempo> <camada>/<total>` (ex.: `🖨 58m 555/876`) |
| online e parada (`IDLE`/`FINISH`/pausa) | só o ícone: `🖨` |
| offline / sem MQTT | invisível |

"Online" = o primeiro relatório chegou da impressora (ela publica temperatura/wifi o
tempo todo), então não depende de um campo específico. Fica no grupo dos condicionais.
Quem alimenta é `i3/scripts/bambu-status.sh`, por MQTT na LAN.

A porcentagem (`mc_percent`) ficou **de fora** de propósito: ela e as camadas são a
mesma informação em unidades diferentes, e o texto já ia a 186px (mais largo que o
relógio). Com tempo + camadas fica em ~124px. O tempo vem de `mc_remaining_time`
(minutos) e é formatado como `1h35` ou `36m`.

O que **não** está no dotfiles (é por máquina e tem segredo):

- `~/.config/bambu/printer.env` (chmod **600**): `BAMBU_HOST`, `BAMBU_SERIAL`,
  `BAMBU_CODE` (o *access code* da impressora, em *Settings → Network*).
- `~/.config/bambu/bbl-ca.pem`: o CA auto-assinado da Bambu. `mosquitto_sub --insecure`
  **não basta** — ele valida a cadeia mesmo assim. Dá para extrair da própria
  impressora:

  ```sh
  openssl s_client -connect <ip>:8883 -showcerts </dev/null 2>/dev/null |
    awk '/BEGIN CERT/{n++} n==2' | sed -n '/BEGIN CERT/,/END CERT/p' > ~/.config/bambu/bbl-ca.pem
  ```

Como descobrir a impressora sem perguntar nada a ninguém: a **porta 8883** aberta na
LAN é o MQTT dela, e o certificado traz o serial no CN
(`openssl s_client … | openssl x509 -noout -subject` → `CN=01P00C630601760`, emissor
`O=BBL Technologies`).

Dois detalhes do protocolo que custam tempo:

- a impressora manda **atualizações parciais** (só o que mudou) — `total_layer_num`
  costuma vir só na resposta completa, então o script pede
  `{"pushing":{"sequence_id":"1","command":"pushall"}}` em `device/<serial>/request`
  ao conectar e de 2 em 2 minutos;
- se a conexão cair, o script termina e a polybar reinicia (`tail = true`);
- quando a impressora cai **durante** a impressão, o script morre, a polybar reinicia e
  o módulo fica com o último texto (não há timeout de staleness — se incomodar, dar
  validade ao dado);
- ao ler campos com `read`, **não** use tab como `IFS`: tab é IFS "branco", então
  `read` come as pontas e `[<tab>435<tab>]` chega como `e=435`. O script usa `|`
  como separador (`join("|")` no jq).

O `mosquitto-clients` (para o `mosquitto_sub`/`pub`) é o único pacote extra aqui.

## 5.3 Clique nos blocos (detalhes)

`i3/polybar/scripts/module-detail.sh <assunto>` é chamado no clique e manda uma
notificação (xfce4-notifyd) com o que não cabe na barra: `battery`, `wifi`, `cpu`,
`memory`, `sound`, `mic`, `clock`. O `-r` é fixo por assunto, então clicar de novo
substitui o cartão em vez de empilhar.

Pegadinha que custa tempo: **no polybar 3.7.2 só `custom/script`, `custom/text` e
`sound` (middle/right) leem `click-*`**. Os módulos `internal/*` (cpu, memory,
battery, network, date) **ignoram** a opção sem avisar. Neles o clique é uma
**action tag** no formato:

```ini
; internal/cpu, internal/memory, internal/battery...
format = %{A1:~/.i3/polybar/scripts/module-detail.sh cpu:} <label>%%{A}
; internal/date — a tag precisa ficar no LABEL (no format só a 1ª palavra clica)
label = %{A1:~/.i3/polybar/scripts/module-detail.sh clock:}%date% %time%%{A}
```

No `sound` (pulseaudio) o clique **esquerdo** é o mute interno; os detalhes ficam no
**direito**, igual ao `mic` (que já usa o esquerdo para mutar). `custom/script`
aceita `click-left` normal (é o caso do `battery-health` e do `mic`).

Para testar sem adivinhar a posição do módulo: tirar um screenshot da barra, achar
os blocos pelo fundo (`#272727` / `#3f3f3f`) numa linha sem texto e clicar no centro
com `xdotool mousemove X 1066 click 1`, olhando o `dbus-monitor --session
"interface='org.freedesktop.Notifications',member='Notify'"`.

## 6. Primeiro login — o que o `install.conf.yaml` não faz

1. Tema do popup de notificação (é uma propriedade do xfconf, não um arquivo):
   ```
   xfconf-query -c xfce4-notifyd -p /theme -s xfce4-notifyd
   ```
2. Confirmar **quem** é o dono das notificações (tem que ser o xfce4-notifyd):
   ```
   busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications \
          org.freedesktop.Notifications GetServerInformation
   ```
   Se responder `dunst`, o override de `~/.local/share/dbus-1/services/` não está
   no lugar (ou o dunst subiu antes).
3. Layout do teclado: ajustar no Control Center (`super+c` → Keyboard) e conferir
   `gsettings get org.gnome.desktop.input-sources sources`. **Não** usar
   `setxkbmap`: no flashback quem manda é o `gnome-settings-daemon`, e um
   `setxkbmap` na mão é sobrescrito.
4. Reiniciar a polybar depois de qualquer mudança de config:
   `pkill -x polybar && ~/.i3/scripts/i3-polybar-reload.sh &`

## 7. Armadilhas conhecidas (sintoma → causa → correção)

| sintoma | causa | correção |
|---|---|---|
| barra dupla; `super+i` traz a barra de volta | pacote `regolith-i3-i3xrocks` presente | `apt remove` (ver §2) |
| `super+Return` abre e fecha na hora | `x-terminal-emulator` → ptyxis | `wm.program.terminal: xfce4-terminal` |
| `i3 -C` acusa `Duplicate keybinding` em tudo | o checker não lê Xresources | validar atalho **na sessão** (xdotool), não no `-C` |
| `Duplicate keybinding` só para **uma** tecla nova | a tecla já é de um bind do Regolith **via variável** | ver a tabela de teclas ocupadas abaixo |
| popup de notificação não aparece / feio | dunst sem tema, disputando o D-Bus | override em `~/.local/share/dbus-1/services` (vence `/usr/share`) |
| popup com moldura quadrada em volta do cartão | borda de cliente do i3 na janela do popup | `for_window … border none` + `no_focus` (`81_notifications.conf`) |
| ícone some da barra | o codepoint não existe na fonte e a polybar **descarta** | ver `Dropping unmatched character` no log e trocar o glifo |
| módulo com **só** o ícone não aparece | script termina sem `\n` (`printf`) | terminar a saída com newline |
| espaço no fim de um valor do config "desaparece" | a polybar tira whitespace das bordas | pôr o espaço **entre** elementos do format, ou na saída do script |
| `${colors.x}` no `exec` chega literal | referência só é expandida em format | ler a cor com `xrescat` dentro do script |
| dois vizinhos com a mesma cor na listra | módulo vazio não desenha nada e consome a alternância | condicionais na ponta esquerda, sem cor |
| ícone colorido no canto da barra | system tray (`nm-applet`, `solaar`) | comentar `tray-position` |
| bloco de módulo muda de largura/cola no vizinho | o `format-*` novo não tem `format-*-padding` (o padding é por formato) | declarar `format-<estado>-padding` igual aos outros formatos |
| campo do `read` chega com o valor da coluna ao lado | `IFS` com **tab**: tab é IFS branco, então `read` remove as pontas e colapsa | usar um separador não branco (`|`, `;`) com `IFS` correspondente |
| `mosquitto_sub --insecure` ainda reclama de certificado | o CA da Bambu é auto-assinado e o `--insecure` do mosquitto 2.x não pula a cadeia | usar `--cafile` com o CA extraído da impressora |
| duas polybar ao mesmo tempo | dois `i3-polybar-reload.sh` concorrentes (exec_always + manual) | o script tem `flock` **antes** do `pkill`, então o segundo sai sem matar nada |
| módulo de longa duração duplicado a cada restart | `pkill -9 polybar` **não** mata os filhos (o módulo fica órfão, e no caso da impressora mantém a conexão MQTT) | o `i3-polybar-reload.sh` dá `pkill -f` nos scripts longos antes de subir a polybar |
| `exec_always` não roda em `i3-msg reload` (aqui) | comportamento desta sessão (testado com um `touch`) | usar `exec` para processos de longa duração; `exec_always` só vale no start |
| módulo de BT vazio/intermitente | `solaar show` leva ~7 s e o `interval` mata o comando | `interval = 30` |
| `Invalid network interface` no log | nome de interface de outra máquina | `WIFI_INTERFACE`/`WIRED_INTERFACE` (§8) |
| `mic-volume.sh` sem leitura | `pacmd` não existe no PipeWire | usar `pactl` |
| brilho travado em 0 | tampa fechada / `intel_backlight` = 0 | testar com a tampa aberta (`brightnessctl` se preciso) |
| duas janelas com borda roxa (parece dois focos) | o i3 pinta a "última focada do container" com `focused_inactive` (`x.c`: `con == TAILQ_FIRST(&parent->focus_head)`) e no dracula essa borda é o **mesmo roxo** do foco | override no `Xresources`: `wm.client.focused_inactive.color.{border,indicator,child_border}` = `#44475a` (a cor da `unfocused`) |
| `click-left` num módulo da barra não faz nada | no polybar 3.7.2 só `custom/script`, `custom/text` e (middle/right) `pulseaudio` leem `click-*`; `internal/*` ignora | usar action tag `%{A1:cmd:}…%{A}` no `format` (no `date`, no `label`) — §5.3 |
| reload da barra não aplica a config nova | o script rodava a polybar em foreground e segurava o `flock` para sempre; todo reload saía no `flock -n` | subir a polybar em background com `9>&-` e só soltar o lock depois da janela existir (sem `setsid`, que devolve na hora e duplica barras) |
| três barras empilhadas (y=1002/1028/1054) | cada polybar viva ocupa um dock e empurra as outras para cima | `pkill polybar` e conferir `pgrep -cx polybar` = 1 antes de abrir issue |
| atalho antigo do scratchpad não faz mais nada | a tecla foi reaproveitada: `super+shift+minus` virou **gaps −12** (`35_gaps`) e `super+shift+Return` virou o **browser** | usar os do Regolith: `super+ctrl+m` (manda) e `super+ctrl+a` (mostra/esconde) |

**Teclas que o Regolith já ocupa (e que enganam):** os binds usam variáveis
(`$wm.binding.up` = `k`), então um `grep '$mod+k'` no config **não acha nada**. Já estão
tomadas: `super+h/j/k/l` = foco (esquerda/baixo/cima/direita), `super+b` = Bluetooth,
`super+Shift/k/j/h/l` = move a janela, `super+ctrl+m` = manda pro scratchpad e
`super+ctrl+a` = mostra/esconde o scratchpad. Por isso o atalho de layout é
**`super+m`** — `super+k` faz o i3 acusar `Duplicate keybinding` (mask 0x40, keysym k)
e abrir o i3-nagbar.

No `Xresources` o `split vertical` (`super+v`) vem **desligado**
(`wm.binding.split_v: F35`): o Dalton usa `super+Backspace`, que é o `split toggle`
(alterna H/V). **Não** usar `NoSymbol` — ele desliga o bind, mas o i3 loga
`Could not translate string to key symbol` a cada reload. `F35` é keysym válido e não
existe no teclado: o bind nunca dispara e o log fica limpo. `super+g` (`split
horizontal`) continua.

Para ver o mapa real de teclas (com as variáveis resolvidas), monte um config
"efetivo" trocando `set_from_resource $var res default` por `set $var <valor>` e
inlinando os `include`; nesse arquivo os `bindsym` mostram a tecla de verdade.

## 8. Configuração por máquina

Isto **muda** de máquina para máquina:

- **Interfaces de rede**: o config lê `${env:WIFI_INTERFACE}` e
  `${env:WIRED_INTERFACE}`; o `i3-polybar-reload.sh` detecta `wl*`/`en*` no
  `/sys/class/net` quando as variáveis não vêm do ambiente. Para fixar:
  `export WIFI_INTERFACE=…` antes de subir a sessão.
- **Monitor**: `PRIMARY_DISPLAY` (o script pega o `primary` do `xrandr`).
- **Bateria**: `primary_battery = BAT0` em `i3/polybar/config` (`ls /sys/class/power_supply`)
  e o limite de "baixa" em `battery.low-at` no `i3/regolith/Xresources`.
- **Dispositivos Bluetooth**: os nomes no `exec` dos módulos (`TUNE|EDIFIER`,
  `MX`, `AnnePro2`) são os daqui; ajuste em `i3/polybar/config`.

## 9. Checklist de validação

```
# sessão e WM
pgrep -x i3 && xrandr --query | grep primary

# bateria baixa: limite e aviso
xrescat battery.low-at
pgrep -af battery-alert.sh

# paleta: veio do Xresources?
xrescat polybar.background polybar.highlight polybar.ok

# barra: 1 janela só, sem erro e sem glifo descartado
xwininfo -root -children | grep -c 'polybar-main'
grep -E 'error|Dropping unmatched' <(pkill -x polybar; ~/.i3/scripts/i3-polybar-reload.sh 2>&1)

# notificações
notify-send teste 'deve aparecer com o cartão arredondado'

# teclado
gsettings get org.gnome.desktop.input-sources sources
xdotool key super+m            # o módulo keymap da barra deve trocar de us para de

# atalhos principais
# super+Return  terminal | super+space janelas | super+r apps | super+e PATH
# super+p powermenu | Print flameshot | super+Esc trava a tela
# super+comma   próximo workspace livre | super+shift+comma manda e fica
# super+alt+comma manda e acompanha | super+ctrl+m scratchpad (manda)
# super+ctrl+a  scratchpad (mostra/esconde)

# cliques na barra (detalhes): cpu, memória, bateria, relógio e wi-fi no esquerdo;
# áudio e mic no direito (no esquerdo do sound/mic o clique muta)
```

## Ideias registradas (não implementadas)

### Cores do Xresources nos pickers do rofi

O rofi **não** lê Xresources, mas aceita sobrescrever as variáveis do tema na hora da
chamada — testado:

```
rofi -theme listpick.rasi -theme-str '* { bg: #ff0000ff; }'   # a janela fica vermelha
```

Os dois conjuntos de temas declaram as mesmas variáveis (`al/bg/bga/fga/fg/ac`):
`i3/rofi/dialogs/colors.rasi` (usado por `super+space`, `super+r`/`super+e` e
`askpass.sh`) e `polybar/scripts/powermenu/colors.rasi` (usado pelo `super+p` e pelo
confirm/message).

Para ligar tudo ao Xresources: um helper `i3/scripts/rofi-colors.sh` que imprime
`* { ... }` a partir de `xrescat`, e cada chamada ganha `-theme-str "$(…)"` — os pontos
são `rofi-launcher.sh` (apps/run), um modo `windows` novo para o `super+space` (o bind
direto não aceita aspas), o `askpass.sh` e as 3 chamadas do powermenu. Os `colors.rasi`
versionados ficam como fallback.

Duas variantes de paleta:

| opção | efeito |
|---|---|
| **A** reusar `polybar.*` | linha selecionada `#383838` → **`#3f3f3f`** (`highlight`) e borda `#e53935` → **`#EF5350`** (`alert`) — uma paleta para o desktop todo |
| **B** chaves novas `rofi.*` | valores atuais preservados (`bga #383838`, `ac #e53935`), só centraliza a configuração |

Decisão (2026-12-12): **não mexer agora**; fica registrado para quando der vontade.

## Links

- Instalação: https://regolith-desktop.com/docs/using-regolith/install/
- Upgrade para 26.04: https://regolith-desktop.com/docs/howtos/upgrade-ubuntu-to-26-04/
- Release 3.5: https://regolith-desktop.com/docs/reference/releases/regolith-3.5-release-notes/
- Customizar o i3 no Regolith: https://regolith-desktop.com/docs/howtos/customize-i3-configuration/
