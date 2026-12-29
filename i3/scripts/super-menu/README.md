# Super menu hierárquico (rofi)

Menu hierárquico do rofi com os domínios do desktop: **Áudio, Bluetooth, Wifi,
Emoji e Vídeo**. Roda como **modo script** do rofi — cada seleção re-invoca o
script pelo ambiente (`ROFI_RETV`/`ROFI_INFO`/`ROFI_DATA`) e o stdout é o
protocolo do rofi.

## Como abrir e navegar

- **`super+space`** abre o picker de janelas; digitar **`>`** (ou `Ctrl+Tab`)
  troca para o modo `menu` **na mesma janela/campo** (`rofi-launcher.sh windows`
  usa `-modes "window,menu:$HOME/.i3/scripts/super-menu/menu.sh"` e
  `-kb-mode-next "Control+Tab,greater"`).
- A raiz tem **Áudio, Bluetooth, Wifi, Emoji e Vídeo**; selecionar entra no
  submenu.
- **`Ctrl+Backspace`** (`kb-custom-1`, `ROFI_RETV=10`) sobe um nível; **`Esc`**
  fecha o rofi.
- Ao voltar de um submenu, o rofi re-seleciona o item de origem. Se o índice não
  couber na lista anterior (<3 redes no Wifi, ou a linha única do Vídeo), a
  origem é **rotacionada para o primeiro lugar** (ver pegadinhas abaixo).
- O **Emoji** também abre direto no **`super+shift+semicolon`**
  (`rofi-launcher.sh emoji`).
- O **Wifi** também abre direto no **`super+shift+w`** (`rofi-launcher.sh wifi`);
  aberto direto, `Ctrl+Backspace` não sobe (só `Esc` fecha). O `super+w` segue
  sendo o painel de Wi-Fi do Control Center do Regolith.
- O Bluetooth do Control Center continua no `super+b` do Regolith. O antigo
  menu bluetooth do rofi no `super+shift+b` (`rofi-bluetooth.sh`) foi removido
  em 2026-12-28.

## Arquivos

| arquivo | papel |
|---|---|
| `menu.sh` | entrypoint do modo `menu`: raiz (5 itens), tela `Vídeo`, dispatch por `ROFI_INFO`/`ROFI_DATA` e navegação de volta |
| `audio.sh` | submenu de Áudio |
| `bluetooth.sh` | submenu de Bluetooth |
| `wifi.sh` | submenu de Wifi |
| `emoji.sh` | submenu de Emoji (lista/cache/`xclip`) |
| `emoji-data.py` | gera o TSV de emojis a partir dos dicionários do IBus + shortcodes |
| `emoji-shortcodes.tsv` | shortcodes do Slack/GitHub (extraído de `iamcal/emoji-data`) |

Quem chama o super menu é `../rofi-launcher.sh` (`windows`, `emoji` e `wifi`).

## Domínios

| domínio | script | o que faz |
|---|---|---|
| **Áudio** | `audio.sh` | Saída (`pactl list sinks`, `●` no default; trocar move os `sink-inputs`), Entrada (`sources`, esconde `.monitor`; trocar move os `source-outputs`), Volume da saída/entrada em **±5%** (clamp 0–100) e **Mudo** (alterna e troca o ícone). É o MVP: não tem perfis nem volume por aplicativo |
| **Bluetooth** | `bluetooth.sh` | Lista `bluetoothctl devices` com 3 ícones de estado (Connected/Paired/Trusted); ao selecionar, um submenu com Connected/Paired/Trusted para alternar (conectar/desconectar, parear/remover, confiar/desconfiar). Power/Scan/Pairable/Discoverable estão **comentados** no menu (16/12); o Control Center segue no `super+b` |
| **Wifi** | `wifi.sh` | Lista via `nmcli -t … device wifi list --rescan no` (cache do NetworkManager; abre rápido e dispara um `rescan` assíncrono), dedup por SSID (maior sinal), conectado primeiro e depois por sinal; `●` no conectado (cor de destaque), 󰌾 nas protegidas e 󰌆 nas que já têm perfil/senha salvo. Selecionar rede aberta ou já salva conecta direto; rede nova segura fecha o menu e abre um rofi de senha (`-dmenu -password`, tema/ac do look) e notifica sucesso/falha. Clicar na rede em uso só redesenha. Abre também direto no **`super+shift+w`** (`rofi-launcher.sh wifi`; só `Esc` fecha) |
| **Emoji** | `emoji.sh` + `emoji-data.py` | Lista os emojis dos dicionários do IBus (pt-BR; busca também em inglês, sem acento e por shortcode do Slack/GitHub), com cache em `~/.cache/super-menu/emoji.tsv` (refeito quando dicionário/script fica mais novo). Selecionar **copia com `xclip`** e fecha; o mesmo picker abre direto no **`super+shift+semicolon`** (`rofi-launcher.sh emoji`) |
| **Vídeo** | (no `menu.sh`) | Placeholder `Monitores (em breve)`, nonselectable |

## Dependências

Normalmente já presentes no desktop Ubuntu:

- `pactl` (`pulseaudio-utils`) e `jq` (JSON do `pactl`) — Áudio;
- `bluetoothctl`/`rfkill` (bluez) — Bluetooth;
- `nmcli` (NetworkManager) e `notify-send` (libnotify) — Wifi;
- `python3` + `gi`/IBus e `xclip` — Emoji;
- `xrescat` (x11-xresources) — cores do look (`polybar.foreground`,
  `wm.client.focused.color.border`).

## Protocolo do rofi (modo script) e pegadinhas

- **Formato das linhas:** `texto\0meta\037palavras\037info\037ação` (campos
  separados por `\x1f`; `\0` é NUL de verdade). Cabeçalhos vão em `\0prompt`,
  `\0message`, `\0data`, `\0use-hot-keys`, `\0keep-selection`,
  `\0new-selection`, `\0no-custom`, `\0markup-rows`. O stdout do helper é só o
  protocolo — comandos externos vão para `/dev/null`.
- **`\0` no mawk:** no mawk do Ubuntu o `\0` dentro do formato do `printf`
  trunca a string (sem newline e sem meta/info). O `emoji.sh` emite o NUL com
  `%c` e 0 no `awk`; no `sh` comum o `printf '…\0…'` funciona.
- **`keep-selection`/`new-selection` (rofi 2.0.0):** `keep-selection: true`
  precisa vir já na primeira resposta do modo (por isso todos os menus mandam
  `true` e nunca `false`). `new-selection: N` só vale se `N` couber na lista
  **anterior** — por isso o Wifi manda a contagem de redes no `\0data`
  (`wifi:menu:<n>`) e o `menu.sh` cai no fallback de rotação quando `n < 3`; o
  Vídeo também rotaciona (tem 1 linha fixa).
- **Voltar (`Ctrl+Backspace`):** vira `ROFI_RETV=10` (`kb-custom-1` via
  `use-hot-keys` + `\0data`). O `menu.sh` decide o nível pelo `ROFI_DATA` e sobe;
  `audio.sh` e `bluetooth.sh` tratam o próprio `ROFI_RETV=10` (volta para o
  menu do domínio).
- **`-theme-str`:** precisa de quebra de linha entre blocos (`{...}\n{...}`);
  sem isso o primeiro bloco engole o resto como valor do último campo.
- **Markup:** os nomes (SSID, alias do device) passam por escape de Pango
  (`&`, `<`, `>`); o `markup-rows` está ligado nos menus.
- **Wifi:** `nmcli device wifi list` sozinho faz `--rescan auto` e **espera o
  scan (~7 s)** quando o cache passa de 30 s; o menu usa `--rescan no` e dispara
  `nmcli device wifi rescan` em background para a próxima abertura. O terse do
  `nmcli` escapa `:` e `\` com `\` — o `split_terse` do `awk` desfaz.
