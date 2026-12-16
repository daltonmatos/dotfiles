---
name: menu-config-generico-rofi
description: Menu genérico estilo rofi (campo de texto, filtro incremental e submenus) para mudar configurações do desktop.
type: idea
cards: []
repos: [dotfiles]
tags: [rofi, polybar, i3, desktop, configuracao, picom]
updated: 2026-12-14
---

# Menu de configuração genérico (estilo rofi)

## O que é

Uma estrutura **genérica** de menu — no espírito do rofi: uma casca com campo de
texto, filtro incremental e submenus (escolhe → entra no próximo nível → volta)
— para **mudar configurações** do desktop sem editar arquivo e recarregar na
mão. A mesma casca serviria para paleta/tema, layout, monitores, atalhos, perfil
de energia, módulos da barra etc.

## Como o rofi entrega isso (levantado em 2026-12-14)

- **As três peças visuais são nativas do tema `.rasi`** (rofi **1.7.5**, o desta
  máquina — conferido no `-help`):
  - **transparência**: `window { transparency: "real"; }` — o `"real"` **já** está
    no `i3/rofi/dialogs/listpick.rasi`; o que falta é o **alpha na cor**
    (`background-color: #272727CC`), porque hoje o `@bg: #272727FF` é opaco.
    `"screenshot"` é o fallback quando **não** há compositor;
  - **cantos redondos**: `border-radius` (hoje `0px` em tudo — é escolha, não
    limitação);
  - **só o campo, centralizado**: `listview { enabled: false; }` + o
    `location: center` que já existe.
- **Depende do compositor (picom):** a transparência **real** e a **sombra** ao
  redor da janela de cantos redondos são do picom. O dotfiles não tem mais config
  de picom (23ª rodada) — vale o `picom.conf` do look ativo
  (`/usr/share/regolith-look/<look>/picom.conf`; no `ayu-dark`, `corner-radius = 0`,
  `detect-rounded-corners = false` e `shadow-ignore-shaped = true`, ou seja, sombra
  retangular, sem acompanhar cantos). Se o menu tiver cantos redondos e a sombra
  precisar acompanhar, é override em `~/.config/regolith3/picom/config` (1º da
  cadeia) ou ajuste no look.
- **Aninhamento não é nativo** — é script que se re-invoca (um nível por
  chamada do rofi):
  1. `-modi "menu:script"` + `-show menu`: o script emite as opções do nível; a
     seleção re-invoca o rofi com o nível seguinte;
  2. `rofi -dmenu` recursivo (um `case` por nível, o script se re-invoca com o
     nível seguinte) — é o padrão dos "applets" da coleção adi1090x;
  3. `-combi-modi` junta fontes numa lista **plana** (não aninha).

  "Voltar" é só re-invocar o nível anterior. O **único** aninhamento nativo é
  `rofi -show filebrowser` / `-show recursivebrowser` (navegação por diretórios,
  entrando e voltando) — serve de referência de UX.
- **Referência de tema:** a coleção [adi1090x/rofi](https://github.com/adi1090x/rofi)
  (8,9k estrelas) tem *Launchers*, *Applets* e *Powermenus* com exatamente esse
  visual — campo centralizado, cantos redondos, transparência e menus aninhados.
  Usar como **referência de `.rasi`**, **não** como pacote: o `setup.sh` dela
  sobrescreve `~/.config/rofi`, que aqui é do dotfiles
  (`install.conf.yaml:29-30`). O powermenu antigo do Dalton vinha de lá e foi
  removido em 2026-12-13 (paleta fora da do desktop).
- **Alternativas "rofi-like":** as mais bonitas hoje são **Wayland-only** e
  **não** rodam no i3/X11 — `fuzzel`, `wofi`, `walker`, `anyrun`, `sherlock`,
  `tofi`, `yofi`, `nwg-launchers`. Em X11+Wayland: `ulauncher`, `albert`,
  `onagre`; só X11: `kupfer`. Conclusão: **no X11, rofi é o caminho** (e existe o
  fork `rofi-wayland` se um dia a sessão virar Wayland). *Lista do conhecimento do
  agente — o `websearch` estava fora (403) na sessão de 2026-12-14.*
- **A semente já está no repo:** o `i3/scripts/powermenu.sh` é um menu de **um
  nível** com o tema do dotfiles (`listpick.rasi`) — é a base natural da casca.

## Por que pode valer

- Hoje muita coisa é "editar o dotfiles + `xrdb`/reload" (Xresources, polybar,
  i3): um menu encurta o ciclo e evita erro de digitação.
- O rofi já está no setup (`super+space`, `super+r`, `super+e`) e tem modos
  customizados (`-modi`), então a casca não precisa ser escrita do zero.
- Combina com a ideia já registrada de levar a paleta do Xresources para os
  pickers do rofi (uma fonte de cor só) e com o powermenu, que já é uma árvore
  de menus.

## Gatilho para retomar

Quando aparecer a terceira configuração que dá vontade de mudar "na hora"
(paleta, layout, brilho…), ou quando o powermenu precisar de mais um nível.

> **A implementação NÃO foi feita** (2026-12-14): o que existe é o levantamento
> acima. Quando quiser, pedir a casca — seriam **dois arquivos novos**, **sem
> tocar** nos launchers atuais (`super+space`/`super+r`/`super+e`/`super+p`):
> **(1)** um tema com raio + alpha (ex.: `dialogs/menu.rasi`, partindo do
> `listpick.rasi`) e **(2)** um script de menu com 2 níveis de exemplo (ex.:
> `i3/scripts/rofi-menu.sh`), no molde do `powermenu.sh`.
