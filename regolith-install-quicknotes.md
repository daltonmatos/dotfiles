# Regolith (i3) + polybar — handoff de instalação

Handoff **parametrizado**: o objetivo é chegar no mesmo setup em outra máquina
(Ubuntu 24.04 ou 26.04), sem depender de memória de quem escreveu. O que é fino
já está versionado no dotfiles; aqui fica o que **não** vem de graça do
repositório — e as decisões que só fazem sentido sabendo o porquê.

**Referência de estado** (não é requisito, é o que foi validado): Ubuntu 26.04
(`resolute`), Regolith **3.5**, `i3-wm 4.25.1`, `polybar 3.7.2`,
`regolith-look-dracula`. Ubuntu 24.04 (`noble`) roda o **mesmo 3.5** — muda o
codename do repositório (§3.1) e o **i3**: no 24.04 ele é o **4.23** do Ubuntu
(o Regolith não empacota o i3), então 4.25.1 só existe no 26.04. Nada do
dotfiles depende de recurso do 4.25.

## Como usar este documento

1. Rode o **pré-voo** (§1) na máquina alvo e guarde a saída. Ele responde 90% das
   dúvidas que o resto do documento teria que adivinhar.
2. Passe pela **matriz de variantes** (§2) para saber o que muda naquela máquina.
3. Siga as seções na ordem. Onde aparecer `<alguma-coisa>`, é o valor que o
   pré-voo achou.
4. O que é **daquela máquina** (browser, bateria, monitor…) **não** entra em
   arquivo versionado — vai para `~/.config/regolith3/Xresources.d/machine`
   (§8).

**Regras para quem executa** (vale para humano ou agente):

- **Não instale o que já existe.** O pré-voo diz o que falta; `apt install` do
  que já está instalado é ruído.
- **Não escolha o browser pela cabeça:** detecte (§1), use o que a máquina tem e
  só instale com o OK do dono.
- **`sudo` é do dono da máquina.** Peça o comando, não rode sem OK.
- **Não reinicie a sessão** (logout/reboot) sem avisar — é o único passo que
  derruba o trabalho aberto.
- **Não edite valor de máquina em arquivo versionado.** Use o
  `Xresources.d/machine` (§8); assim `git status` continua limpo e o setup não
  vaza de uma máquina para a outra.

## 1. Pré-voo (descobrir a máquina)

Cole o bloco inteiro e guarde a saída. Muitos `FALTA` numa máquina nova é o
esperado — é a lista de compras.

```sh
# --- sistema ---
. /etc/os-release && echo "distro: $PRETTY_NAME | codename: $VERSION_CODENAME | arch: $(dpkg --print-architecture)"
echo "sessão: ${XDG_SESSION_TYPE:-?} / ${XDG_CURRENT_DESKTOP:-?}"

# --- Regolith: tem? qual versão? de qual repo? ---
dpkg -l | awk '/^ii/ && $2 ~ /^regolith-/ {print $2, $3}' | sort
apt-cache policy regolith-desktop 2>/dev/null | sed -n '1,3p'
cat /etc/apt/sources.list.d/regolith.* 2>/dev/null

# --- X11 disponível? ---
ls /usr/share/xsessions/ 2>/dev/null
command -v i3 >/dev/null && i3 --version

# --- browser: existe? snap, deb ou stub do apt? ---
for b in chromium chromium-browser google-chrome google-chrome-stable firefox; do
  command -v "$b" >/dev/null && echo "$b -> $(readlink -f "$(command -v "$b")")"
done
snap list 2>/dev/null | awk 'NR == 1 || /chromium|firefox/'

# --- hardware que a barra usa ---
ls /sys/class/power_supply/          # nome da bateria (BAT0, BAT1, …)
ls /sys/class/net/ | grep -E '^(wl|en)'   # interfaces de rede
fc-list 2>/dev/null | grep -ci 'FiraMono Nerd'   # fonte dos ícones

# --- ferramentas do dotfiles ---
for c in polybar rofi xfce4-terminal xfce4-notifyd flameshot solaar pactl iw \
         mosquitto_sub dotbot; do
  printf '%-16s %s\n' "$c" "$(command -v "$c" || echo FALTA)"
done

# --- notificações: quem a sessão manda subir e o que está instalado ---
xrescat wm.program.notifications          # 3.4: rofication; 3.5: vazio (D-Bus decide)
dpkg -l | awk '/^ii/ && $2 ~ /rofication|dunst|xfce4-notifyd/ {print $2, $3}'
busctl --user status org.freedesktop.Notifications 2>/dev/null | head -3
```

Como ler o que importa:

| saída | significa |
|---|---|
| `codename:` | é o valor de `Suites:` no repositório (§3.1) |
| `dpkg -l` vazio de `regolith-*` | instalação do zero (§3.1–3.3) |
| `regolith-*` com `3.4.x` | ou atualiza para 3.5 (§3.2) ou fica no 3.4 (testar §9) |
| `chromium -> …/snap/…` | é snap; `chromium-browser` do apt é um stub que instala o snap |
| `FALTA` em polybar/rofi/etc. | entra no `apt install` de §3.6 |
| `FiraMono Nerd` = 0 | a fonte do dotfiles não foi linkada/`fc-cache` (§4) |
| `xrescat wm.program.notifications` | `3.4` executa esse programa direto (rofication); vazio no 3.5 |
| `busctl` respondendo `dunst` ou `rofication` | o daemon certo não está no lugar (§5) |
| `busctl` respondendo `gnome-shell` | você está na sessão GNOME/Wayland, não no Regolith — normal |

## 2. Matriz de variantes

| a máquina é… | o que muda | onde |
|---|---|---|
| **Ubuntu 24.04 `noble`** | só o codename do repo; o 3.5 existe para noble | §3.1 |
| **Ubuntu 26.04 `resolute`** | referência deste documento | §3.1 |
| **já tem Regolith 3.4** | trocar o componente `v3.4` → `v3.5` e `apt full-upgrade` | §3.2 |
| **não tem Regolith** | instalar do zero | §3.1–3.3 |
| **já tem Regolith 3.5** | pular para §3.4 (barra) e §4 (dotfiles) | — |
| **tem chromium (snap) / chrome (deb) / firefox** | ajustar `wm.program.browser` **por máquina** | §3.5 + §8 |
| **tem look diferente de dracula** | o dotfiles põe `regolith.look.path` no Xresources | §3.3 + §8 |
| **Regolith 3.4 (rofication)** | além do override de D-Bus, a sessão executa o rofication direto → `wm.program.notifications` | §5 |
| **só sobe Wayland/GNOME** | este setup é X11 (i3); escolher a sessão X11 no login | §6 |
| **sem bateria / sem Wi-Fi** | módulos ficam vazios — é o comportamento, não erro | §9 |

### Decisões que o dotfiles assume

| item | escolha | por quê |
|---|---|---|
| sessão | **X11** (`regolith-session-flashback`) | as configs são de i3; Wayland não entra |
| look | **dracula** | `regolith.look.path` no `i3/regolith/Xresources` |
| barra | **polybar do dotfiles** | a barra do Regolith (i3bar/i3xrocks) é removida |
| terminal | `xfce4-terminal` | o default (`x-terminal-emulator` → ptyxis) sai na hora |
| browser | o da máquina (`chromium` na referência) | `wm.program.browser` (§8) |
| notificações | `xfce4-notifyd` | dunst sem tema disputa o nome (§5) |
| screenshot | `flameshot gui` no `Print` | não existe a UI do GNOME Shell |
| launchers | rofi | `super+space` janelas (e o **super menu** com `>`/`Ctrl+Tab`; §7.4), `super+r` apps, `super+p` powermenu, `super+shift+;` emoji, `super+shift+w` wifi |
| teclado | layouts do **gsettings** | `super+m` cicla; `setxkbmap` é sobrescrito |
| foco | `focused_inactive` na cor da `unfocused` | o dracula pinta as duas de roxo (§9) |

## 3. Regolith

### 3.1 Repositório

```sh
wget -qO - https://archive.regolith-desktop.com/regolith.key |
  gpg --dearmor | sudo tee /usr/share/keyrings/regolith-archive-keyring.gpg >/dev/null

sudo tee /etc/apt/sources.list.d/regolith.sources >/dev/null <<EOF
Types: deb
URIs: https://archive.regolith-desktop.com/ubuntu/stable
Suites: <codename>
Components: v3.5
Architectures: <arch>
Signed-By: /usr/share/keyrings/regolith-archive-keyring.gpg
EOF

sudo apt update
```

- `<codename>` = `noble` (24.04) ou `resolute` (26.04) — o pré-voo imprime.
- `<arch>` = `amd64` (ou `arm64`).
- `Components: v3.5` **fixa** a release; `main` segue a última (não use, muda debaixo
  dos pés). O site oficial mostra a variante de uma linha
  (`deb [...] … noble v3.5`); o arquivo deb822 acima é equivalente.

### 3.2 De 3.4 para 3.5

Não é reinstalação, é troca de componente:

```sh
grep -r 'v3\.4' /etc/apt/sources.list.d/regolith.*        # confirma o que está lá
sudo sed -i 's/v3\.4/v3.5/' /etc/apt/sources.list.d/regolith.*
sudo apt update
sudo apt full-upgrade
```

Leia as *release notes* do 3.5 antes: alguns pacotes saíram/sumíram
(`remontoire` → ilia, `regolith-unclutter-xfixes`, `gtklock` em algumas distros).
Se algo que existia sumir, é esperado e não quebrou o setup.

**`full-upgrade` não troca a versão do Ubuntu.** Ele só resolve dependências
(instalando/removendo pacotes) dentro das fontes atuais; trocar 24.04 → 26.04 é
`do-release-upgrade`, outro comando (e ele **desabilita** a linha do Regolith).
Ainda assim, `full-upgrade` aplica **todos** os pendentes das outras fontes
também — numa máquina com controle de mudança, revise antes:

```sh
sudo apt full-upgrade -s    # simulação: veja Installed/Removed/Upgraded
```

O que se espera no **noble** (3.4 → 3.5): ~43 upgrades de `regolith-*`, ~12
pacotes **novos** (dependências: `i3xrocks-*`, `regolith-i3-next-workspace`,
`unclutter-xfixes`, `slop`) e **0 remoções** — o `regolith-unclutter-xfixes` é
*upgraded*, não removido, e o `remontoire` já não existe (é ilia). O sinal de
alerta é remoção de pacote **fora** da cadeia do Regolith. Depois do upgrade:
`cat /etc/regolith/version` → `REGOLITH_VERSION=3.5`.

**Na máquina do trabalho (2026-12-15) foi:** **59 upgraded + 6 novos, 0 remoções** — os 6 novos são
`regolith-i3-touchpad-gestures`, `regolith-wallpaper-cycle`, `regolith-i3-wallpaper-folder`,
`regolith-i3-workspace-memory`, `regolith-wm-quick-toggles` e `unclutter-xfixes`; os `regolith-*`
foram para `4.13.1`. O `full-upgrade` levou **também** os pendentes das outras fontes (`kubectl`,
`google-cloud-cli`, `teamviewer-host`, `libgphoto2-*`). Três coisas que morderam:

- um **404 transitório** do `security.ubuntu.com` (mirror dessincronizado) **aborta tudo** com
  exit 100 antes de instalar — é só repetir (o mesmo arquivo voltou 200);
- use `-o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold` para **não travar**
  em prompt de config (o shell não-interativo fica pendurado);
- o `needrestart` reinicia serviços no fim e **tentou reiniciar o `falcon-sensor`** (CrowdStrike):
  o `ExecStartPre` falhou com `219/CGROUP` e o unit ficou `failed` (os processos antigos seguiam
  vivos) — **o reboot resolve**.

Ordem que funciona (cada passo depende do anterior):

1. trocar o componente e `apt update` (acima);
2. `apt full-upgrade` — é ele que traz os `regolith-*` e as dependências;
3. **só depois** `apt remove regolith-i3-i3xrocks` (§3.4) — antes, o
   `full-upgrade` o reinstala;
4. `apt install regolith-look-dracula` + o que faltar (§3.6);
5. `dotbot` (§4), logout e sessão X11 (§6).

**Se decidir ficar no 3.4:** funciona, mas confira os atalhos que dependem de
config do Regolith (o mapa está em §9): `super+comma`/`shift`/`alt` (workspace
livre), `super+ctrl+m`/`super+ctrl+a` (scratchpad) e `super+v` desligado. Se
algum não existir, a config dele mudou de lugar — procure com
`grep -rn '<ação>' /usr/share/regolith/`.

### 3.3 Sessão e look

```sh
sudo apt install regolith-desktop regolith-session-flashback regolith-look-dracula
```

- `regolith-session-flashback` = sessão **X11** (o i3).
- `regolith-session-sway` = Wayland — **não** instale para este setup.
- O look pode ser trocado mesmo depois (o dotfiles aponta o `dracula`).
- **Trocar de look:** **`super+alt+l`** abre o seletor (`regolith-look-selector`, no ilia) — o
  atalho é do Regolith (`20_ilia`, `wm.binding.look_selector: l`); o dotfiles **não** mexe nele.
- **Só 3 looks vêm por padrão** (`default`, `dracula`, `lascaille`); o repo tem **12**. Cada look é
  um pacote e puxa o **tema GTK + ícones + uma Nerd Font** (ex.: `gruvbox` → `gruvbox-gtk` +
  `moka-icon-theme` + `fonts-nerd-font-cousine`). Para instalar o resto:

  ```sh
  sudo apt install regolith-look-{ayu,ayu-dark,ayu-mirage,blackhole,gruvbox,i3-default,nevil,nord,solarized-dark}
  ```

- **Wallpaper (desktop e tela de bloqueio):** o do dotfiles (o `nature-sunrise`) vence o look
  **porque** está no `~/.config/regolith3/Xresources` — o arquivo do usuário é re-mergeado
  **depois** do look (`regolith-session-common.sh`). Vale para os dois: `regolith.wallpaper.*`
  **e** `regolith.lockscreen.wallpaper.*` — **sem** as chaves de lockscreen, ela segue o tema.

### 3.4 Remover a barra do Regolith

```sh
sudo apt remove regolith-i3-i3xrocks
```

Se o pacote não existir, siga — já não há barra do Regolith para conflitar. O
que ele faz: traz o bloco `bar {}`/i3bar e o `super+i` (que só alterna
`dock` ↔ `hide` e reabre o problema de barra dupla).

### 3.5 Browser

Detecte primeiro (bloco do pré-voo). O dotfiles **não** instala browser:

| o que a máquina tem | ação |
|---|---|
| chromium (snap) | nada; é o valor de referência |
| google-chrome (deb) | nada; `wm.program.browser: google-chrome-stable` (§8) |
| firefox | nada; `wm.program.browser: firefox` (§8) |
| nenhum | **perguntar** ao dono qual instalar; sugestões abaixo |

O bind é `systemd-run --user --scope $wm.program.browser`, então o valor tem que
ser um **binário no PATH** (não um id de desktop como o default
`gtk-launch …`). `google-chrome-stable` e `chromium` funcionam assim; se o
binário não existir, o atalho não dá erro visível — só não abre nada.

```sh
# chromium (snap) — precisa do snapd ativo
sudo snap install chromium
# google-chrome — baixar o .deb oficial e: sudo apt install ./google-chrome-stable_current_amd64.deb
# firefox
sudo apt install firefox
```

### 3.6 Pacotes extras

```sh
sudo apt install polybar rofi xfce4-terminal xfce4-notifyd flameshot \
                 solaar pulseaudio-utils iw
```

- `pulseaudio-utils` = `pactl` (o `mic-volume.sh` e o clique de áudio falam com o
  PipeWire por ele).
- `iw` = o clique no Wi-Fi (`module-detail.sh wifi`); sem ele o módulo do Wi-Fi
  mostra "sem conexão" mesmo conectado.
- `solaar` = bateria do mouse Logitech (o módulo chama `solaar show` sob demanda).
- Só se houver impressora Bambu: `sudo apt install mosquitto-clients` (§7.2).
- A fonte **FiraMono Nerd Font** vem do dotfiles; `fc-cache` depois (§4). Sem ela
  a barra perde todos os ícones.

## 4. Dotfiles

```sh
git clone git@github.com:daltonmatos/dotfiles.git ~/.dotfiles
python3 -m pip install --user dotbot        # ou: sudo apt install python3-pip
cd ~/.dotfiles && dotbot -c install.conf.yaml
fc-cache -f ~/.fonts
```

Confira os links que importam:

```sh
ls -l ~/.config/regolith3 ~/.i3 ~/.config/polybar 2>/dev/null
readlink -f ~/.config/regolith3/Xresources
```

Esperado: `~/.config/regolith3 → ~/.dotfiles/i3/regolith`,
`~/.i3 → ~/.dotfiles/i3` e o override de notificação em
`~/.local/share/dbus-1/services/` (§5).

## 5. Notificações (qual daemon manda no `org.freedesktop.Notifications`)

Vários daemons disputam esse nome — e **quem chega primeiro fica**. São duas
mecânicas, e elas **não** são uma por versão:

| quem sobe | quando aparece | como o dotfiles resolve |
|---|---|---|
| **rofication**, executado pela sessão (`82_rofication-ilia` → `$wm.program.notifications`) | quando o pacote `regolith-wm-rofication-ilia` está instalado — é *Recommends* de `regolith-wm-config`/`regolith-session-flashback` e **vem junto no 3.4**; o partial é o mesmo no 3.5 (4.13.1) | `wm.program.notifications` aponta para o xfce4-notifyd |
| **dunst**, por ativação D-Bus | quando o dunst está instalado e nada subiu outro daemon antes | override em `~/.local/share/dbus-1/services/` (vence `/usr/share`) |

Daemon iniciado pela sessão pega o nome **antes** de qualquer ativação D-Bus —
por isso o override sozinho não resolve em máquina que veio do 3.4. Em máquina
onde `regolith-wm-rofication-ilia` **não** está instalado, o partial nem existe
e quem decide é o D-Bus (a chave fica sem uso).

O dotfiles traz a chave (necessária onde o partial existe):

```xres
#undef linux
wm.program.notifications: /usr/lib/x86_64-linux-gnu/xfce4/notifyd/xfce4-notifyd
```

- `#undef linux` é necessário: `linux` é macro pré-definida do `cpp` e o caminho
  viraria `x86_64-1-gnu` sem aviso.
- em **arm64**, não edite isto no repo: sobrescreva `wm.program.notifications`
  com o caminho `aarch64-linux-gnu` no `Xresources.d/machine` (§8.1).

Passos:

```sh
sudo apt install xfce4-notifyd
cd ~/.dotfiles && dotbot -c install.conf.yaml    # cria o override de D-Bus
```

Depois de logar na sessão, o visual (raio/borda/cor) é uma propriedade do xfconf:

```sh
xfconf-query -c xfce4-notifyd -p /theme -s xfce4-notifyd
```

Verificação (tem que dizer `xfce4-notifyd`):

```sh
busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications \
       org.freedesktop.Notifications GetServerInformation
notify-send teste 'deve aparecer com o cartão arredondado'
```

Se responder outro daemon:

| resposta | significado | correção |
|---|---|---|
| `dunst` | algo subiu o dunst direto (fora do D-Bus) | `systemctl --user mask --now dunst.service`; `pkill -x dunst` |
| `rofication` | é 3.4 e o `wm.program.notifications` não pegou | conferir `xrescat wm.program.notifications` e o `xrdb` aplicado (§8.1); `pkill -x rofication` para testar |
| `gnome-shell` | você está na sessão GNOME, não no Regolith | entrar na sessão X11 (§6) |

## 6. Sessão e primeiro login

1. Logout → no GDM escolher a sessão **Regolith** (X11). Se só aparecer Wayland,
   confira `ls /usr/share/xsessions/` (o pacote `regolith-session-flashback`
   precisa estar instalado) — e não siga com a sessão errada.
2. Depois do login:

```sh
echo "$XDG_SESSION_TYPE $XDG_CURRENT_DESKTOP"   # x11 / regolith
pgrep -x i3
xrandr --query | grep primary
pgrep -x polybar
```

3. Se a barra não subir, o log do script aparece no `journalctl --user`;
   rode `~/.i3/scripts/i3-polybar-reload.sh` e veja o erro.

## 7. Depois do login: o que o dotfiles entrega

Não refaça na mão o que já está no repositório:

- `i3/regolith/Xresources`: look, terminal (`wm.program.terminal`), browser
  (`wm.program.browser`), resize mode em `super+shift+r` (o "Refresh Session"
  foi para `super+alt+r`), ilia apps em `super+F12`,
  `wm.bar.mode` como no-op documentado, `split_v` neutralizado, a **paleta da
  polybar** (`polybar.*`) e as teclas do workspace livre/scratchpad.
- `i3/regolith/i3/config.d/`: `80_keybindings.conf` (rofi, flameshot, `super+m`),
  `81_notifications.conf` (sem borda/foco no popup), `85_battery_alert.conf`
  (o aviso de bateria), `99_polybar.conf`, `99_window.conf`.
- `i3/polybar/`: config e scripts. O `i3-polybar-reload.sh` descobre monitor e
  interfaces, mata os módulos de longa duração antes de subir a nova instância e
  tem `flock` para não rodar duas vezes (§9).
- `i3/scripts/`: `xkb-cycle.sh`, `split-status.sh`, `battery-alert.sh`,
  `module-detail.sh`, `powermenu.sh`, `rofi-launcher.sh`, `status-gpg-key-expire.sh`
  e `super-menu/` (o super menu hierárquico do rofi, §7.4).
  (O `lock.sh` saiu em 2026-12-13: chamava `betterlockscreen`, que não existe aqui, e o
  `Super+Esc` do Regolith já trava a tela.)
- `desktop/`: override D-Bus do `org.freedesktop.Notifications`, tema do popup e
  `autostart/solaar.desktop` (anula o daemon do solaar).

### 7.1 A barra (polybar): decisões que não são óbvias

- **Paleta no Xresources.** As cores moram em `i3/regolith/Xresources`
  (`polybar.*`) e o `[colors]` do `i3/polybar/config` só referencia:
  `background = ${xrdb:polybar.background:#272727}`. O `battery-health.sh` lê as
  mesmas chaves com `xrescat`, porque a polybar **não** expande `${...}` dentro
  do `exec` (chega literal no `/bin/sh`). Trocar cor = `xrdb` + reload da barra.
- **Listra de fundo**: `background-alt = ${colors.highlight}`, o mesmo tom do
  workspace focado. Ela alterna **só** na sequência de módulos que nunca fica
  vazia; os condicionais (`gpg-key-status`, `next-spacex-launch`,
  `battery-health`, `wired-network`, `bambu-status`) ficam na ponta esquerda
  **sem** `format-background`. Motivo: módulo vazio não desenha nada (nem fundo,
  nem margem), então entraria na conta da alternância e deixaria dois vizinhos da
  mesma cor.
- **System tray desligada** (`tray-position` comentado): os únicos clientes eram
  `nm-applet` e `solaar` — ícones coloridos e redundantes com os módulos. O
  `nm-applet` segue rodando (dá os diálogos de senha do Wi-Fi); o autostart do
  solaar é anulado (~100 MB a menos) e a bateria do mouse é lida sob demanda.
- **Bateria + saúde**: `battery-health` fica à direita do `battery` com o mesmo
  `format-background`, então leem como um bloco só. A underline do script tem os
  **mesmos três estados** do `module/battery`: `polybar.ok` com a carga cheia,
  `polybar.foreground` descarregando e `polybar.alert` (vermelho) em
  `battery.low-at` ou abaixo. Cada `format-*` precisa do seu
  `format-*-padding`: sem ele o bloco encolhe quando muda de estado.
- **Brilho do painel**: `module/brightness` (custom/script, `interval = 1`) mostra
  `󰃠 NN%` (`md-brightness`, U+F00E0) lendo `brightness`/`max_brightness` do
  `/sys/class/backlight/intel_backlight` (fallback: primeiro `/sys/class/backlight/*`).
  **Some com a tampa fechada** (linha vazia lendo `/proc/acpi/button/lid/*/state`,
  mesmo padrão do Netskope) e quando não há backlight. O scroll (`scroll-up`/
  `scroll-down`) sobe/desce **10%** (clamp 0–100) chamando `i3/polybar/scripts/
  brightness.sh inc|dec`, que grava pelo **`logind`** (`SetBrightness ssu backlight
  <device> <valor>`) — sem sudo nem `xbacklight`/`brightnessctl`. Fica entre
  `battery-health` e `sound` com `background-alt`; é condicional (some com a tampa
  fechada): fechado, a alternância original fica intacta (`battery`+`battery-health`
  alt → `sound` bg); aberto, o `brightness` (alt) encosta no `battery-health` (alt) e
  repete a cor — trade-off aceito (16/12).
- **Bateria baixa**: um único limite, `battery.low-at` no Xresources, alimenta as
  duas pontas — o `low-at` do módulo e o `i3/scripts/battery-alert.sh`, que manda
  notificação pelo xfce4-notifyd e **repete a cada 5 min** (com `-r 4242`, a nova
  substitui a anterior). O script sobe no login pelo `85_battery_alert.conf`.
- **Split da janela em foco**: `module/split-status` (custom/script com
  `tail = true`) fica em `modules-left` **antes** do `xwindow`, e escuta o IPC do
  i3 (`window`/`binding`/`workspace`) para imprimir o layout do container **pai**
  da janela focada. O `binding` no subscribe é o que faz o `super+Backspace`
  atualizar (ele não gera evento de `window`/`workspace`).
- **Atualizações pendentes**: `module/apt-updates` (custom/script, `interval =
  1800`, condicional — sem background) mostra `📦 <n>` (`fa-cube`, U+F1B2) e
  acrescenta `󰋘` (`cod-debug_restart`, U+EAD2) quando
  `/var/run/reboot-required` existe. Conta o que o **`apt upgrade` instalaria**
  (`Inst` da simulação), não o `apt list --upgradable`: este inclui os adiados
  por **faseamento** ("deferred due to phasing"), que o apt segura por dias até
  a máquina entrar na onda — o número ficaria parado parecendo atualização
  presa. O clique (`module-detail.sh updates`) mostra acionáveis ×
  disponíveis/faseados, a idade do cache do apt (que só muda num `apt update`),
  o reboot e os nomes.
- **Internet "de verdade"**: `module/internet` (custom/script, `interval = 60`,
  condicional) checa **gateway → DNS → HTTP 204** (`connectivitycheck.gstatic.com`)
  e só aparece quando alguma camada falha: `fa-cloud` (U+F0C2) na cor normal,
  com **underline** vermelha (`format-underline = ${colors.alert}`) — o mesmo
  vocabulário do "bateria baixa". Pega o caso que o ícone do Wi-Fi não pega: link
  conectado sem internet (portal cativo, DNS fora). O clique
  (`module-detail.sh internet`) diz qual camada caiu.
  O `format = %{O-8}<label>` compensa o **bearing** do glifo: no tamanho 11 a
  tinta dos ícones fica ~2,5 px à direita dentro do avanço, e sem o offset o
  vão esquerdo fica maior que o direito e a linha parece descentralizada. Com
  `-8`: margens 1/1 e vãos 12/11. Se trocar o glifo (ou o tamanho da fonte),
  reajuste o offset olhando a linha.
- **Status do GitHub**: `module/github-status` (custom/script, `interval = 60`,
  condicional) lê `githubstatus.com/api/v2/status.json` e só aparece quando há
  algo: octocat `fa-github` (U+F09B) com **underline vermelha** enquanto houver
  incidente e **verde** pelos **5 min seguintes à resolução** (janela de
  sinalização; o carimbo da resolução fica em
  `$XDG_RUNTIME_DIR/github-status.state`). Sem resposta da API ele fica
  **escondido** e o estado não é tocado (quem avisa de rede caída é o
  `internet`; erro aqui não é incidente do GitHub).
  **A cor das duas underline vem do código de saída:** `format-underline` é
  estático por módulo, e tag no label não serve (a underline do **texto** cobre só
  o avanço do glifo — metade do bloco). Então o módulo usa `format` (vermelho)
  quando o script sai **0** e `format-fail` (verde) quando ele sai **1** — com
  `format-fail-padding = 1` e `label-fail = %output%` para o bloco ficar igual.
  Ou seja: **sair ≠ 0 aqui quer dizer "resolvido", não erro**.
  O clique (`module-detail.sh github-status`) mostra o indicador e cada incidente
  aberto **só pelo título**, com **link clicável** — o `xfce4-notifyd` anuncia
  `body-hyperlinks` e renderiza `<a href>` azul/sublinhado. O link é a URL
  **canônica** (`githubstatus.com/incidents/<id>`, montada com o `id` do
  incidente): o payload só traz `shortlink` (`stspg.io`, o encurtador do
  Statuspage), que não é usado.
  *Pegadinha:* a underline só aparece porque o `[bar/base]` tem
  **`underline-size = 2`**; sem essa chave o polybar não desenha a linha
  (descoberto em 2026-12-13, testando o módulo numa barra de probe).
- **Latência TCP (fixo)**: `module/ping` (custom/script, `interval = 10`,
  sempre visível) mostra `⇅ <n>ms` — `fa-arrows_alt` (U+F07D) e o
  `time_connect` do `curl` na **443** do alvo. Sem ICMP de propósito: em rede
  corporativa o ping é o primeiro a ser bloqueado. Ele fica **logo à direita do
  `wireless-network`, com o mesmo `format-background`** (os dois leem como um
  status só: rede + latência), e a listra depois segue no `cpu` sem recolorir
  ninguém. O número não tem ícone (`14ms`) e o `format = %{O-6}<label>` puxa o
  texto para a esquerda, encostando no wifi **sem remover o padding dele** (o
  respiro à esquerda do ícone continua); o vão entre os dois fica sem clique, e
  as regiões (wifi × ping) não se sobrepõem. O alvo é configurável por máquina
  (`ping.tcp.host`/`ping.tcp.port` no `Xresources`, §8.1) e o clique
  (`module-detail.sh ping`) mostra três amostras com mín/méd/máx e para na
  primeira falha. Formatação: até 1 s em `ms` (`999ms`); acima de 1 s **trunca**
  para segundos inteiros com `+` (`4.6s` → `+4s`, "a partir de"); o
  `--connect-timeout 5` estourado mostra `+5s`. Falha que **não** é timeout
  (recusa, DNS, sem rota) mostra `—`, e nunca some.
- **Containers rodando**: `module/containers` (custom/script, `interval = 30`,
  condicional) mostra `<logo> <n>` — o logo segue o runtime (`dev-docker`,
  U+E7B0, ou `dev-podman`, U+E866). Some com 0 containers ou sem runtime. O
  clique (`module-detail.sh containers`) lista nome (imagem) dos 8 primeiros; o
  módulo roda `docker ps -q` a cada 30 s, então não use em máquina sem docker.
- **Espaçamento**: a polybar remove whitespace das **bordas** de um valor de
  config, então `<ícone> ` não funciona — o espaço tem que ficar **entre**
  elementos (`<ícone> <label>`, com label vazio) ou vir da saída do script.

### 7.2 Status da impressora (Bambu Lab) — opcional, por máquina

`module/bambu-status` tem três estados:

| impressora | na barra |
|---|---|
| imprimindo (`gcode_state = RUNNING`) | `🖨 <tempo> <camada>/<total>` (ex.: `🖨 58m 555/876`) |
| online e parada (`IDLE`/`FINISH`/pausa) | só o ícone |
| offline / sem MQTT | invisível |

"Online" = o primeiro relatório chegou (ela publica temperatura/wifi o tempo
todo). A porcentagem (`mc_percent`) ficou **de fora** de propósito: é a mesma
informação das camadas, em outra unidade, e o texto já passaria da largura do
relógio.

O clique no módulo (`module-detail.sh bambu`) abre uma conexão MQTT curta
(4 s), pede `pushall` e mostra peça, estado, %, camadas, tempo restante,
temperatura do bico/mesa e os filamentos do AMS — os dados já chegam para o
módulo, então é só reaproveitar.

O que **não** está no dotfiles (é por máquina e tem segredo):

- `~/.config/bambu/printer.env` (chmod **600**): `BAMBU_HOST`, `BAMBU_SERIAL`,
  `BAMBU_CODE` (o *access code*, em *Settings → Network* da impressora).
- `~/.config/bambu/bbl-ca.pem`: o CA auto-assinado. `mosquitto_sub --insecure`
  **não basta** (valida a cadeia mesmo assim). Extrair da própria impressora:

  ```sh
  openssl s_client -connect <ip>:8883 -showcerts </dev/null 2>/dev/null |
    awk '/BEGIN CERT/{n++} n==2' | sed -n '/BEGIN CERT/,/END CERT/p' > ~/.config/bambu/bbl-ca.pem
  ```

Como achar a impressora sem perguntar: a **porta 8883** aberta na LAN é o MQTT
dela e o certificado traz o serial no CN
(`openssl x509 -noout -subject` → `CN=01P0…`, emissor `O=BBL Technologies`).

Detalhes do protocolo que custam tempo:

- a impressora manda **atualizações parciais** — `total_layer_num` costuma vir só
  na resposta completa, então o script pede
  `{"pushing":{"sequence_id":"1","command":"pushall"}}` ao conectar e a cada 2 min;
- se a conexão cair, o script termina e a polybar reinicia (`tail = true`);
- a impressora tolera **poucos clientes MQTT** ao mesmo tempo e de vez em quando
  **não responde** à conexão nova (~1 em 10, medido com 10 conexões curtas seguidas;
  o módulo da barra já segura uma conexão permanente). Quem abre uma conexão curta
  precisa de **retentativa** — e de `timeout` por tentativa, senão uma impressora
  desligada prende o `mosquitto_sub` no TCP até o timeout do kernel e o cartão só
  aparece **minutos** depois do clique (medido: 405 s sem `timeout`, 19 s com ele);
- se ela cair **durante** a impressão (nenhum relatório por **20 s**; dá para mudar
  com `BAMBU_STALE_SECS` no `printer.env` ou no ambiente), o watchdog (`read -t` do
  bash) reseta o estado e imprime linha vazia — o módulo some; o stream continua
  aberto e o próximo relatório mostra de novo sem reiniciar. Se a conexão MQTT cair
  de vez (EOF), o script limpa o label, sai e a polybar reinicia (`tail = true`);
- ao ler campos com `read`, **não** use tab como `IFS`: tab é IFS "branco" e come
  as pontas. O script usa `|`.

### 7.3 Clique nos blocos (detalhes)

`i3/polybar/scripts/module-detail.sh <assunto>` manda uma notificação com o que
não cabe na barra: `battery`, `wifi`, `cpu`, `memory`, `sound`, `mic`, `clock`,
`updates`, `bambu`, `containers`, `internet`, `ping`, `github-status`.
O `-r` é fixo por assunto, então clicar de novo substitui o cartão.

Pegadinha: **no polybar 3.7.2 só `custom/script`, `custom/text` e (middle/right)
`pulseaudio` leem `click-*`**. Os `internal/*` (cpu, memory, battery, network,
date) **ignoram** a opção. Neles o clique é uma **action tag** no formato:

```ini
; internal/cpu, internal/memory, internal/battery…
format = %{A1:~/.i3/polybar/scripts/module-detail.sh cpu:} <label>%%{A}
; internal/date — a tag precisa ficar no LABEL (no format só a 1ª palavra clica)
label = %{A1:~/.i3/polybar/scripts/module-detail.sh clock:}%date% %time%%{A}
```

No `sound` (pulseaudio) o clique **esquerdo** é o mute interno; os detalhes ficam
no **direito**, igual ao `mic`. `custom/script` aceita `click-left` normal.

Para testar sem adivinhar a posição: screenshot da barra, achar os blocos pelo
fundo (`#272727` / `#3f3f3f`) numa linha sem texto e clicar no centro com
`xdotool mousemove X Y click 1`, olhando o
`dbus-monitor --session "interface='org.freedesktop.Notifications',member='Notify'"`.

### 7.4 Super menu hierárquico (rofi)

Os scripts moram em `i3/scripts/super-menu/` e a documentação completa — como
abrir pelo `super+space` com `>`/`Ctrl+Tab`, os domínios (Áudio, Bluetooth, Wifi,
Emoji, Vídeo), dependências e as pegadinhas do protocolo do rofi — está em
[`i3/scripts/super-menu/README.md`](i3/scripts/super-menu/README.md).

## 8. Por máquina (fora do repo)

### 8.1 `Xresources.d/machine`

O Xresources do Regolith é pré-processado com `cpp`. O dotfiles termina com um
include **relativo ao próprio arquivo** (o cpp sempre procura no diretório do
arquivo que inclui, então funciona em qualquer versão da sessão — a 1.2.0 do
3.4 não passa o `-I` que a 1.3.x passa) e **condicional**:

```xres
#if __has_include("Xresources.d/machine")
#include "Xresources.d/machine"
#endif
```

Então cada máquina cria **o seu** arquivo (não versionado, já no `.gitignore`):

```xres
! ~/.config/regolith3/Xresources.d/machine
wm.program.browser: google-chrome-stable
battery.name: BAT1
battery.low-at: 15
ping.tcp.host: connectivitycheck.gstatic.com
ping.tcp.port: 443
! padrões (regex ERE) dos dispositivos Bluetooth, casados no Alias do
! `bluetoothctl devices`; sem a chave valem os defaults do bt-lib.sh
bt.headset: TUNE|EDIFIER
bt.mouse: MX
bt.keyboard: AnnePro2
```

Aplicar:

```sh
xrdb -cpp /usr/lib/regolith/regolith-xres-cpp -merge ~/.config/regolith3/Xresources
i3-msg reload
~/.i3/scripts/i3-polybar-reload.sh
```

O `regolith-xres-cpp` **só existe a partir do 3.5** (vem no `regolith-session-common`
1.3.1); no 3.4 a sessão carrega com `xrdb -I "$HOME/.config/regolith3/Xresources.d"
-merge …`, sem wrapper — conferido nas duas versões. O `machine` funciona nas duas
porque o include é relativo ao próprio arquivo (o bloco no topo desta seção).

(Se o `xrdb` reclamar de macro — ver o `#undef linux` em §5 — confira o valor com
`xrescat <chave>` antes de confiar.)

Sem o arquivo, nada acontece (o include é condicional) — o default do dotfiles
vale. É o lugar certo para browser, bateria, limite de carga baixa e os
dispositivos Bluetooth (`bt.headset`/`bt.mouse`/`bt.keyboard`; os módulos leem
por `xrescat` no `bt-lib.sh`, porque `${xrdb:…}` não expande no `exec` da
polybar — e o env `BT_HEADSET`/`BT_MOUSE`/`BT_KEYBOARD` vence a chave).

### 8.2 O resto

- **Interfaces de rede**: o config lê `${env:WIFI_INTERFACE}` e
  `${env:WIRED_INTERFACE}`; o `i3-polybar-reload.sh` detecta `wl*`/`en*` no
  `/sys/class/net` quando as variáveis não vêm do ambiente. Para fixar:
  `export WIFI_INTERFACE=…` antes de subir a sessão.
- **Monitor**: `PRIMARY_DISPLAY` (o script pega o `primary` do `xrandr`).
- **Dispositivos Bluetooth**: os módulos passam só o **papel**
  (`headset`/`mouse`/`keyboard`); o padrão (regex ERE) sai de
  `BT_<PAPEL>` > `bt.<papel>` no `Xresources.d/machine` > default do
  `i3/polybar/scripts/bt-lib.sh`. Casa no **Alias** do `bluetoothctl devices`
  (não no MAC); sem device casando o módulo mostra o ícone cortado, e o
  **clique** abre um cartão com o padrão tentado, a origem e os devices
  conhecidos (ajuda a escolher o valor da máquina nova). No device conectado, o
  mesmo cartão mostra nome/MAC, bateria + estado + fonte (BlueZ → UPower →
  solaar; sem nome de aparelho fixo) e sinal, se houver.
- **Layout de teclado**: no Control Center (`super+c` → Keyboard) e confira
  `gsettings get org.gnome.desktop.input-sources sources`. **Não** use
  `setxkbmap`: no flashback quem manda é o `gnome-settings-daemon`.
- **`Print` = flameshot (e não o print do flashback)**: o `gnome-flashback-media-keys` (que o
  `exec` do i3 sobe) segura a tecla `Print` pelo schema
  `org.gnome.gnome-flashback.keybindings`, e ele e o `bindsym Print exec flameshot gui` do
  dotfiles **disputam o grab** da tecla — quando o daemon ganha, o `Print` só "pisca a tela"
  (salvando em `~/Pictures/Screenshot from …png`) e o flameshot nunca abre. Tirar o `Print` do
  schema:

  ```sh
  gsettings set org.gnome.gnome-flashback.keybindings screenshot '[]'
  ```

  O valor é o **default do schema**, então isto é um override no `dconf` (sobrevive ao logout).
  Depois de mudar, o daemon precisa reler e o i3 precisa pegar a tecla de volta:
  `i3-msg reload` + reiniciar o daemon
  (`pkill -f gnome-flashback-media-keys` e
  `i3-msg 'exec --no-startup-id /usr/libexec/gnome-flashback-media-keys'`). Os outros atalhos do
  flashback (`Shift+Print` área, `Alt+Print` janela, `Ctrl+Print` clipboard) **não** brigam com
  o `super+*` do i3 — deixe como estão.

## 9. Armadilhas conhecidas

### Instalação / versão

| sintoma | causa | correção |
|---|---|---|
| `apt update` não acha `regolith-desktop` | `Suites:` com codename errado | 24.04 = `noble`, 26.04 = `resolute` (§1) |
| pacote some depois de atualizar para 3.5 | *release notes* do 3.5 removem/renomeiam alguns | conferir a lista na release note; é esperado |
| `apt remove regolith-i3-i3xrocks` diz que não existe | já removido/já não vem | seguir; só confira que não há barra dupla (§6) |
| sessão **Wayland** no login | instalou `regolith-session-sway` e não a flashback | instalar `regolith-session-flashback` e escolher X11 (§6) |
| `super+Return` abre e fecha na hora | `x-terminal-emulator` → ptyxis | `wm.program.terminal: xfce4-terminal` |

### Sessão / notificações

| sintoma | causa | correção |
|---|---|---|
| popup de notificação não aparece / feio | dunst sem tema, disputando o D-Bus | override em `~/.local/share/dbus-1/services` (vence `/usr/share`) — §5 |
| popup com moldura quadrada em volta do cartão | borda de cliente do i3 na janela do popup | `for_window … border none` + `no_focus` (`81_notifications.conf`) |
| `busctl` responde `dunst` | algum script subiu o dunst fora do D-Bus | `systemctl --user mask --now dunst.service` (§5) |
| `busctl` responde `rofication` (3.4) | a sessão executa o rofication direto, vencendo a ativação D-Bus | `wm.program.notifications` para o xfce4-notifyd (§5) |
| clique no Wi-Fi mostra "sem conexão" e o módulo está conectado | falta o `iw` | `apt install iw` (§3.6) |
| duas janelas com borda roxa (parece dois focos) | o i3 pinta a "última focada do container" com `focused_inactive`; no dracula é o **mesmo roxo** do foco | override no `Xresources`: `wm.client.focused_inactive.color.{border,indicator,child_border}` = `#44475a` |
| sessão cai em **laço de ~6 s** (i3 e a barra voltam sozinhos), ou volta pro GDM do nada | a `regolith-x11.service` é `Type=notify` + `NotifyAccess=all`: **qualquer** processo do cgroup que mande `STOPPING=1` pelo `NOTIFY_SOCKET` faz o systemd **encerrar a sessão** — e o `systemctl` manda isso em **toda** invocação | `unset NOTIFY_SOCKET` no topo de todo script que o i3 sobe (ver a nota abaixo) |
| o **"Logout" do powermenu** só "recarrega tudo" (a sessão volta) | o item fazia `i3-msg exit` — **mata o i3**, o processo principal da unit; com o `Restart=always`, o systemd **reinicia a sessão** em vez de sair | usar `gnome-session-quit --logout` (o do `super+shift+e`) — corrigido no `powermenu.sh` em 2026-12-15 |
| o `Print` só **"pisca a tela"** e não abre o flameshot | o `gnome-flashback-media-keys` ganhou o **grab** do `Print` (schema do flashback) e o bind do i3 nunca dispara; os prints dele vão para `~/Pictures/Screenshot from …png` | §8.2 — `gsettings set … screenshot '[]'`, `i3-msg reload` e reiniciar o daemon |
| a tecla `Print` **não faz nada** (nem pisca) | o i3 está com o grab, mas o `flameshot` não subiu (ele não reclama no journal) | rodar `flameshot gui` num terminal e ver o erro; o bind está em `80_keybindings.conf` |
| login em sessão **X11** (Regolith/i3) cai em **tela preta** (o Xorg sobe, nada carrega); Wayland funciona | `/etc/X11/Xsession.d/90xbrlapi` roda `/bin/xbrlapi` em foreground antes do `exec` da sessão; com `lo` sem `::1` (`99-disable-ipv6.conf`) e IPv6 ativo na wifi, o `xbrlapi` pendura no `connect([::1]:4101)` | `sudo apt-get purge xbrlapi` + pin `-1` em `/etc/apt/preferences.d/no-xbrlapi` (ver a nota do `xbrlapi`, abaixo) |

**A armadilha do `xbrlapi` (tela preta no login X11):** o `/etc/X11/Xsession.d/90xbrlapi`
(do pacote `xbrlapi`, que veio como `Recommends` do `orca` no `ubuntu-desktop`) executa
`/bin/xbrlapi` **em foreground, sem timeout**, antes do `exec $STARTUP` do
`99x11-common_start`. O `xbrlapi` tenta o daemon BrlAPI (unix `/var/lib/BrlAPI/0` → ENOENT;
IPv4 `127.0.0.1:4101` → recusado; IPv6 `[::1]:4101` → **pendura**) — e o `::1` pendura quando
o `lo` está sem `::1` (`/etc/sysctl.d/99-disable-ipv6.conf`: `lo.disable_ipv6 = 1`) mas o
IPv6 está ativo na wifi (o NetworkManager reabilita com `ipv6.method: auto` →
`wlp…disable_ipv6 = 0`, endereço global). Sem IPv6 na wifi o connect falha rápido e o login
sobe — o bug é **intermitente** (depende de o login X11 acontecer depois do IPv6 da wifi
subir). Fix: `sudo apt-get purge xbrlapi` (o `remove` deixa o conffile `90xbrlapi`; o `purge`
tira) + pin negativo em `/etc/apt/preferences.d/no-xbrlapi` (`Package: xbrlapi`,
`Pin: release *`, `Pin-Priority: -1`). Diagnóstico: `sudo journalctl --system -b -N | grep -E
'gdm-x-session|regolith-x11|gnome-session'` (o Xorg sobe e os scripts param depois de
`90x11-common_ssh-agent`), `timeout 3 /bin/xbrlapi` (rc=124),
`strace -f -e trace=connect,socket /bin/xbrlapi`, `sysctl net.ipv6.conf.lo.disable_ipv6`.
Alternativa à remoção: `nmcli con mod '<perfil>' ipv6.method disabled`. Detalhe:
`opencode/memory/conhecimento/xbrlapi-pendura-xsession-ipv6.md`.

**A armadilha do `NOTIFY_SOCKET` (por que ela engana):** o **i3 limpa o `NOTIFY_SOCKET` do
próprio ambiente** — mas **depois** de rodar os `exec`/`exec_always` iniciais. Então só quem sobe
**na janela de startup** herda a variável (o `99_polybar.conf` é um `exec_always`); rodar o mesmo
comando à mão, minutos depois, **não** derruba nada — o que faz o diagnóstico parecer mentira.
Hoje o `i3/scripts/i3-polybar-reload.sh` começa com `unset NOTIFY_SOCKET`, e a regra vale para
qualquer script novo chamado por `exec`/`exec_always` que vá subir outra coisa (ou chamar
`systemctl`). Para pegar o autor em flagrante: `systemctl --user log-level debug` e procure
`Got notification message from PID … (STOPPING=1)` — o PID diz quem mandou.

### Barra (polybar)

| sintoma | causa | correção |
|---|---|---|
| barra dupla; `super+i` traz a barra de volta | pacote `regolith-i3-i3xrocks` presente | `apt remove` (§3.4) |
| `i3 -C` acusa `Duplicate keybinding` em tudo | o checker não lê Xresources | validar atalho **na sessão** (xdotool), não no `-C` |
| `Duplicate keybinding` só para **uma** tecla nova | a tecla já é de um bind do Regolith **via variável** | ver "teclas ocupadas" abaixo |
| ícones somem da barra (`Dropping unmatched character`) | a fonte do dotfiles era da geração **v2** do Nerd Fonts e o config usa glifos da **v3** (Octicons, MDI, Codicons) | o dotfiles agora traz a **v3** (`fonts/nerdfonts-firamono-regular.otf`); em máquina já montada: `git pull` + `fc-cache -f ~/.fonts` |
| módulo com **só** o ícone não aparece | script termina sem `\n` (`printf`) | terminar a saída com newline |
| espaço no fim de um valor do config "desaparece" | a polybar tira whitespace das bordas | pôr o espaço **entre** elementos do format, ou na saída do script |
| `${colors.x}` no `exec` chega literal | referência só é expandida em format | ler a cor com `xrescat` dentro do script |
| módulo de BT com ícone apagado | device fora do ar, `bluetooth.service` inativo ou Alias diferente do `bt.<papel>` | clique no módulo: o cartão mostra o padrão/origem e os devices conhecidos; ajuste `bt.<papel>` no `Xresources.d/machine` (§8.1) |
| dois vizinhos com a mesma cor na listra | módulo vazio não desenha nada e consome a alternância | condicionais na ponta esquerda, sem cor |
| ícone colorido no canto da barra | system tray (`nm-applet`, `solaar`) | comentar `tray-position` |
| bloco de módulo muda de largura/cola no vizinho | o `format-*` novo não tem `format-*-padding` (o padding é por formato) | declarar `format-<estado>-padding` igual aos outros formatos |
| `click-left` num módulo da barra não faz nada | no polybar 3.7.2 só `custom/script`, `custom/text` e (middle/right) `pulseaudio` leem `click-*`; `internal/*` ignora | action tag `%{A1:cmd:}…%{A}` no `format` (no `date`, no `label`) — §7.3 |
| reload da barra não aplica a config nova | o script rodava a polybar em foreground e segurava o `flock` para sempre; todo reload saía no `flock -n` | subir a polybar em background com `9>&-` e só soltar o lock depois da janela existir |
| reloads seguidos empilham barras | a polybar demora segundos pra sair no TERM (espera os módulos `tail`); o script desistia em 5 s e subia outra | matar **antes** `battery-health.sh`/`bambu-status.sh`/`split-status.sh`, esperar até 15 s e dar `pkill -9` se travar |
| duas/três barras empilhadas | reloads concorrentes (cada polybar viva ocupa um dock e empurra as outras para cima) | `pkill polybar`; conferir `pgrep -cx polybar` = 1 |
| duas polybar ao mesmo tempo | dois `i3-polybar-reload.sh` concorrentes | o script tem `flock` **antes** do `pkill`, então o segundo sai sem matar nada |
| módulo de longa duração duplicado a cada restart | `pkill -9 polybar` **não** mata os filhos (o módulo fica órfão; a Bambu mantém o MQTT) | o `i3-polybar-reload.sh` dá `pkill -f` nos scripts longos antes de subir |
| `exec_always` não roda em `i3-msg reload` (aqui) | comportamento desta sessão (testado com um `touch`) | usar `exec` para processos de longa duração |
| módulo de BT vazio/intermitente | se só o `solaar show` (~6–7 s, último recurso da bateria) responder, o `interval` mata o comando | BlueZ/UPower respondem antes; se cair no solaar, aumentar o `interval` (mouse já em 120) |
| `Invalid network interface` no log | nome de interface de outra máquina | `WIFI_INTERFACE`/`WIRED_INTERFACE` (§8.2) |
| `mic-volume.sh` sem leitura | `pacmd` não existe no PipeWire | usar `pactl` |
| brilho travado em 0 | tampa fechada / `intel_backlight` = 0 | testar com a tampa aberta (`brightnessctl` se preciso) |

**A armadilha da fonte (por que "sumiram de repente"):** o dotfiles versiona a fonte em `fonts/`
(linkada em `~/.fonts`). Se ela for da geração **v2** do Nerd Fonts, só existem os glifos da faixa
PUA do BMP — e os ícones que o config usa da **v3** (Octicons como o do CPU, Material Design Icons
como teclado/mouse/volume-mudo, Codicons) são **descartados em silêncio** (aparecem só como
`Dropping unmatched character` no log). O `fc-cache -f ~/.fonts` é **obrigatório** depois de trocar
a fonte: sem ele, o fontconfig continua com o cache antigo e os ícones seguem faltando.

**E depois do `fc-cache`, reinicie os apps gráficos.** O `fc-cache` **reescreve** os arquivos de
cache do fontconfig, e os apps já abertos têm esse cache **mapeado em memória** — quando ele é
reescrito por baixo, o app passa a ler lixo e **desenha espaço em branco ou caixinha**. Aconteceu em
2026-12-15 com o `xfce4-terminal` (tela em branco) e com o seletor de fontes do GTK (só caixinhas,
nem os nomes das fontes desenhavam). O susto é grande, mas **não é a fonte**: o arquivo estava
íntegro, o Pango desenhava perfeito e um terminal **novo** já desenhava certo. Basta **fechar e
reabrir** os apps (ou relogar).

### Cartão (YubiKey) / GPG

| sintoma | causa | correção |
|---|---|---|
| abrir o `nvim` acende o YubiKey e pede PIN | o `checker` do LazyVim faz `git fetch` nos plugins **no startup**; o `git/gitconfig` reescrevia `https://github.com/` → SSH, e a única chave do agente é a **do cartão** | `checker.enabled = false` no `nvim/lazyvim/lua/config/lazy.lua` (atualizar com `:Lazy update`) **e** o `insteadOf` comentado |
| `pinentry` em **loop modal** (prende o input; não dá nem para trocar de janela) | dezenas de fetches concorrentes: um prompt cancela o outro (`IPC call has been cancelled`) e ninguém aceita o PIN | emergência: `Ctrl+Alt+F3` → `pkill -u $USER gcr-prompter; gpgconf --kill gpg-agent` → `Ctrl+Alt+F2`. De fundo: o fix acima |
| "sempre pede o PIN" | cache curtíssima **de propósito** (`~/.gnupg/gpg-agent.conf`: `default-cache-ttl 60`, `max-cache-ttl 300`) | é esperado, não é bug; mudar no `gpg-agent.conf` |
| SSH "às vezes" não acha a chave | há **três** agentes na sessão — `gpg-agent` (cartão), gnome-keyring (`/run/user/$UID/keyring/ssh`) e `gcr-ssh-agent` (`/run/user/$UID/gcr/ssh`, pacote `gcr4`, unit ligada por padrão) — e o `SSH_AUTH_SOCK` varia conforme de onde o processo nasceu | deixar só o `gpg-agent` dono do SSH: `systemctl --user mask gcr-ssh-agent.socket` |
| módulo `gpg-key-status` da barra some/atrasa | rodava `gpg -k` a cada **5 s** | hoje lê de um **cache** (TTL 12 h), sempre com `--batch`, e o `interval` é 300 |
| diagnóstico | — | `journalctl --user -f \| grep -E 'scdaemon\|gpg-agent'` mostra `asking for PIN` e `IPC call has been cancelled`; o **ritmo** diz se é um pedido normal ou laço (no laço: ~28 prompts e 58 cancelamentos em um minuto) |

### Protocolo / dados

| sintoma | causa | correção |
|---|---|---|
| campo do `read` chega com o valor da coluna ao lado | `IFS` com **tab** (tab é IFS branco, remove as pontas) | separador não branco (`|`, `;`) com `IFS` correspondente |
| `mosquitto_sub --insecure` ainda reclama de certificado | o CA da Bambu é auto-assinado e o `--insecure` do mosquitto 2.x não pula a cadeia | `--cafile` com o CA extraído da impressora (§7.2) |

**Teclas que o Regolith já ocupa (e que enganam):** os binds usam variáveis
(`$wm.binding.up` = `k`), então um `grep '$mod+k'` no config **não acha nada**.
Já estão tomadas: `super+h/j/k/l` = foco, `super+alt+l` = seletor de look,
`super+b` = Bluetooth (Control Center; o Bluetooth do dia a dia está no super
menu, `super+space` → `>`), `super+Shift/k/j/h/l` = move a janela,
`super+ctrl+m` = manda pro scratchpad e
`super+ctrl+a` = mostra/esconde o scratchpad. As teclas "antigas" de scratchpad
(`super+shift+minus` e `super+shift+Return`) hoje são **outra coisa** — gaps −12 e
o browser; não estranhe se um setup antigo parecer quebrado. Por isso o atalho de layout é
**`super+m`** — `super+k` faz o i3 acusar `Duplicate keybinding` e abrir o
i3-nagbar.

No `Xresources` o `split vertical` (`super+v`) vem **desligado**
(`wm.binding.split_v: F35`): o Dalton usa `super+Backspace`, que é o `split
toggle`. **Não** usar `NoSymbol` — ele desliga o bind, mas o i3 loga
`Could not translate string to key symbol` a cada reload. `F35` é keysym válido
e não existe no teclado: o bind nunca dispara e o log fica limpo.

A mesma receita desliga o REBOOT default do Regolith (que fica em `super+shift+b`):
`wm.binding.reboot: F34` — o reboot mora no powermenu (`super+p`) e o `super+shift+b`
fica livre (o antigo menu bluetooth do rofi saiu em 2026-12-28). **Uma tecla-morta
por bind desligado**: reusar a mesma (`F35` nos dois) faz o i3 acusar
`Duplicate keybinding` no reload.

Para ver o mapa real de teclas (com as variáveis resolvidas), monte um config
"efetivo" trocando `set_from_resource $var res default` por `set $var <valor>` e
inlinando os `include`; nesse arquivo os `bindsym` mostram a tecla de verdade.

## 10. Checklist de validação

```sh
# sessão e WM
echo "$XDG_SESSION_TYPE $XDG_CURRENT_DESKTOP"    # x11 / regolith
pgrep -x i3 && xrandr --query | grep primary
pgrep -x polybar && pgrep -cx polybar            # 1

# browser: o que o super+Shift+Return vai abrir
xrescat wm.program.browser
command -v "$(xrescat wm.program.browser)" || echo "browser do Xresources não existe!"

# notificações
busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications \
       org.freedesktop.Notifications GetServerInformation
notify-send teste 'deve aparecer com o cartão arredondado'

# bateria baixa: limite e aviso
xrescat battery.low-at
pgrep -af battery-alert.sh

# paleta: veio do Xresources?
xrescat polybar.background polybar.highlight polybar.ok

# barra: sem erro e sem glifo descartado
grep -E 'error|Dropping unmatched' <(pkill -x polybar; ~/.i3/scripts/i3-polybar-reload.sh 2>&1)

# teclado
gsettings get org.gnome.desktop.input-sources sources
xdotool key super+m            # o módulo keymap deve trocar de us para de

# atalhos principais
# super+Return terminal | super+space janelas (digite > ou Ctrl+Tab = super menu) | super+r apps
# super+shift+r resize mode (sai com Esc/Enter/super+r) | super+alt+r refresh do look
# super+p powermenu | Print flameshot | super+Esc trava a tela
# super+shift+semicolon emoji (direto) | super+shift+w wifi (direto)
# super+space → > → Áudio/Bluetooth/Wifi/Emoji/Vídeo
# super+comma próximo livre | super+shift+comma manda e fica
# super+alt+comma manda e acompanha | super+ctrl+m / super+ctrl+a scratchpad

# cliques na barra (detalhes): cpu, memória, bateria, relógio, wi-fi,
# atualizações, impressora, containers, internet e status do GitHub no
# esquerdo; áudio e mic no direito
# (no esquerdo do sound/mic o clique muta)

# atualizações: imprime "📦 <n>" (ou linha vazia, sem pendências)
~/.i3/polybar/scripts/apt-updates.sh
# status do GitHub: octocat só com incidente; linha vazia quando tudo ok
~/.i3/polybar/scripts/github-status.sh
```

## Apêndice: ideias registradas (não implementadas)

### Cores do Xresources nos pickers do rofi

O rofi **não** lê Xresources, mas aceita sobrescrever as variáveis do tema na
hora da chamada — testado:

```
rofi -theme listpick.rasi -theme-str '* { bg: #ff0000ff; }'   # a janela fica vermelha
```

Existe **um** conjunto só: `i3/rofi/dialogs/colors.rasi` (`al/bg/bga/fga/fg/ac`),
usado por `super+space`, `super+r` e o **powermenu**
(`super+p`, `i3/scripts/powermenu.sh` usa `powermenu.rasi`, que importa
`listpick.rasi`). O conjunto próprio do menu antigo
(`polybar/scripts/powermenu/colors.rasi` + `styles.rasi`) saiu em 2026-12-13, junto
com o resto do tema do adi1090x. O `askpass.sh`/`askpass.rasi` foram removidos em
2026-12-16 (sem uso desde que o `rofi-menu` antigo saiu no `e79a4e4`).

Esse caminho foi implementado sem helper: `powermenu.sh` e `rofi-launcher.sh`
(modos `apps`/`windows`) leem
`wm.client.focused.color.border` via `xrescat` (fallback `#fba922`) e passam
`-theme-str "* { ac: <cor>; }"`. O `colors.rasi` fica com o vermelho como fallback.

Duas variantes de paleta:

| opção | efeito |
|---|---|
| **A** reusar `polybar.*` | linha selecionada `#383838` → **`#3f3f3f`** (`highlight`) e borda `#e53935` → **`#EF5350`** (`alert`) — uma paleta para o desktop todo |
| **B** chaves novas `rofi.*` | valores atuais preservados (`bga #383838`, `ac #e53935`), só centraliza a configuração |

Decisão (2026-12-12): **não mexer agora**; fica registrado para quando der vontade.
**Atualização (2026-12-16):** o **powermenu**, o **`super+space`** (janelas) e o
**`super+r`** (apps) já acompanham o look na linha de baixo: `i3/scripts/powermenu.sh`
e `i3/scripts/rofi-launcher.sh` (modos `apps`/`windows`) leem
`wm.client.focused.color.border` via `xrescat` (fallback `#fba922`, o mesmo da polybar)
e sobrescrevem `ac` no `-theme-str` (`* { ac: <cor>; }`), então a borda inferior de 4px
segue a mesma cor do underline do workspace focado.

**Polish visual (2026-12-16):** o powermenu ganhou `i3/rofi/dialogs/powermenu.rasi`
(importa `listpick.rasi`; 320px, cantos 8px, `inputbar` radius 6, `listview` compacto
com `lines: 3` e `fixed-height: false`, item selecionado com texto `ac`) e o
`super+space` (`listpick-wide.rasi`) ficou com 800px (era `50%`), cantos/paddings iguais,
placeholder “Filtrar janelas…” no `entry` e `lines: 6` com `fixed-height: false` (a
janela encolhe para o número de janelas em vez de reservar 5 linhas vazias).

**Transparência e terceiro menu (2026-12-16):** os três ganharam fundo com alpha
(`* { bg: #272727E6; bga: #383838E6; }` ~90%; `transparency: "real"` já vem do
`listpick.rasi` e o picom compõe a janela). O `bga` por cima do `bg` deixa inputbar e
item selecionado quase opacos. O `launcher.rasi` (`super+r` apps, rofi drun) recebeu o
mesmo polish: 640px, cantos 8px, `inputbar` radius 6, placeholder “Buscar aplicativo…”,
`lines: 8` com `fixed-height: false`, selected com texto `ac`; screenshot `640x410`
com a borda inferior em `#73B8FF`. O glifo do campo de filtro (`display-drun` em
`i3/rofi/config.rasi`) saiu de U+E9CC (não existe na FiraMono Nerd Font v3 → quadradinho)
para U+F003B (`󰀻`, md-apps, o mesmo `i3xrocks.label.app_launcher`).

**Base, bluetooth e askpass (2026-12-16):** `colors.rasi` centralizou o fundo
translúcido (`bg: #272727E6`, `bga: #383838E6`; o `ac` segue fallback vermelho) e
`listpick.rasi` ganhou o mesmo polish (360px, cantos 8px, inputbar radius 6/padding
8×12, placeholder “Buscar…”, `lines: 7` com `fixed-height: false`, element padding
8×10/radius 4, selected texto `ac`, `element-icon` padding 0). Os temas específicos só
sobrescrevem tamanho/linhas/placeholder. O `rofi-bluetooth.sh` (`super+shift+b`,
removido em 2026-12-28 junto com o bind — o Bluetooth ficou no super menu) lia
`wm.client.focused.color.border` via `xrescat` e mandava
`-theme-str "* { ac: ${ACCENT}; }"` nas duas chamadas; o menu usava a base via
`config.rasi` (screenshot `360x366`, borda inferior `#73B8FF`). `askpass.sh` e
`askpass.rasi` foram **removidos** (sem uso; último caller era o `rofi-menu` antigo,
fora no `e79a4e4`).

**Ilia (2026-12-16):** override só no dotfiles. `i3/regolith/Xresources` ganhou
`ilia.stylesheet: ~/.config/regolith3/ilia.css` (`~/.config/regolith3` é symlink para
`i3/regolith`), e o novo `i3/regolith/ilia.css` estiliza todos os launchers do ilia
(apps, windows, terminal, tracker, keybindings, seletor de look): fundo `#272727`,
selecionado `#383838` com texto `#73B8FF`, cantos 8px, borda inferior 4px `#73B8FF`,
`.filter_entry` radius 6, fonte FiraMono 10pt e notebook. **Diferença:** a janela GTK
do ilia é **opaca** (não tem a transparência real do rofi); o resto acompanha o mesmo
vocabulário visual. Validado com `xrdb` + `i3-msg reload`, `xrescat ilia.stylesheet` e
screenshot do ilia apps (`490x460`, cantos arredondados, borda inferior `#73B8FF`).
Se trocar o look, o destaque do CSS do ilia fica fixo em `#73B8FF` (o rofi continua
dinâmico lendo o xrdb).

## Links

- Instalação: https://regolith-desktop.com/docs/using-regolith/install/
- Compatibilidade: https://regolith-desktop.com/docs/getting-started/compatibility/
- Release 3.5: https://regolith-desktop.com/docs/reference/releases/regolith-3.5-release-notes/
- Release 3.4: https://regolith-desktop.com/docs/reference/releases/regolith-3.4-release-notes/
- Upgrade para 26.04: https://regolith-desktop.com/docs/howtos/upgrade-ubuntu-to-26-04/
- Customizar o i3 no Regolith: https://regolith-desktop.com/docs/howtos/customize-i3-configuration/
- Override de Xresources: https://regolith-desktop.com/docs/howtos/override-xres/
