# desktop

Configuração do **ambiente gráfico** que não é do i3 (`i3/`) nem do shell (`zsh/`):
daemons e overrides de D-Bus, temas de app, config de programa gráfico.

O critério é o destino: se o arquivo mora em `~/.local/share/`, `~/.themes` ou
`~/.config/<app-gráfico>`, é aqui. Config do i3 fica em `i3/`, do editor em
`nvim/`, e assim por diante.

Hoje tem: `dbus/` (quem é o daemon de notificação), `notifyd/` (o estilo do
popup) e `autostart/` (apps do GNOME que não devem subir). Candidatos naturais
no futuro: `flameshot.ini`, `xfconf` de canais simples.

## `autostart/solaar.desktop`

Desliga o daemon do **solaar** (`solaar --window=hide`, ~100 MB) que o GNOME
sobe sozinho: ele existia só para o ícone na system tray, e a polybar desligou a
tray. A bateria do mouse continua na barra porque o módulo
`logitech-m720-status` chama `solaar show` sob demanda (~4 s, a cada 120 s).

O override usa `Hidden=true` + `X-GNOME-Autostart-enabled=false` no
`~/.config/autostart/`, que é o jeito do XDG de anular o arquivo equivalente do
`/etc/xdg/autostart/`. Para voltar: apagar o link.

## `dbus/org.freedesktop.Notifications.service`

Faz o **`xfce4-notifyd`** ser o daemon de notificações, no lugar do `dunst`
(o dunst sem `dunstrc` usa o tema default, bem feio).

Por que um override e não só instalar o xfce4-notifyd: o pacote do `dunst`
(`/usr/share/dbus-1/services/org.knopwob.dunst.service`) e o do xfce
(`/usr/share/dbus-1/services/org.xfce.xfce4-notifyd.Notifications.service`)
reivindicam o **mesmo** nome. Um arquivo em `~/.local/share/dbus-1/services/`
tem precedência sobre `/usr/share/` na ativação do D-Bus, então este link
responde pela notificação e o dunst nem é iniciado (não precisa mascarar a
unit; testado com o `dunst.service` desmascarado).

### Em outra máquina

```sh
sudo apt install xfce4-notifyd
./install   # dotbot cria ~/.local/share/dbus-1/services/org.freedesktop.Notifications.service
```

Se algum script de sessão iniciar o `dunst` direto (fora do D-Bus), ele rouba o
nome. Aí sim: `systemctl --user mask --now dunst.service`.

## `notifyd/theme/xfce-notify-4.0/gtk.css`

Tema do popup de notificação: raio de 8px, fundo dracula quase opaco, borda
`#6272a4` e sombra. O resto do visual continua vindo do tema GTK (`Dracula`);
este CSS só sobrescreve `#XfceNotifyWindow`.

O `xfce4-notifyd` procura o arquivo em `<tema>/xfce-notify-4.0/gtk.css` dentro
de `~/.themes` ou `/usr/share/themes`. O link do dotbot cria
`~/.themes/xfce4-notifyd` → `desktop/notifyd/theme`, e a ponte é a propriedade
`/theme` do canal `xfce4-notifyd`:

```sh
xfconf-query -c xfce4-notifyd -p /theme -n -t string -s xfce4-notifyd
```

Detalhe que custou uma iteração: `window`/`decoration` também precisam ir a
transparente. O popup é uma janela GTK normal, e o tema desenha o **retângulo
quadrado** dela por baixo do cartão arredondado (o raio aparecia, mas com uma
moldura quadrada em volta). Zerando `window` e `decoration` sobra só o
`#XfceNotifyWindow`, e a `margin` dá espaço para a sombra.

Esse `xfconf` **não** é versionado: o XML do canal
(`~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-notifyd.xml`) guarda também
`/applications/known_applications`, que muda a cada app que notifica (diff
eterno). Por isso o passo acima é manual/documentado.

