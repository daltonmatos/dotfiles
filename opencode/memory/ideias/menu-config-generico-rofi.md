---
name: menu-config-generico-rofi
description: Menu genérico estilo rofi (campo de texto, filtro incremental e submenus) para mudar configurações do desktop.
type: idea
cards: []
repos: [dotfiles]
tags: [rofi, polybar, i3, desktop, configuracao]
updated: 2026-12-12
---

# Menu de configuração genérico (estilo rofi)

## O que é

Uma estrutura **genérica** de menu — no espírito do rofi: uma casca com campo de
texto, filtro incremental e submenus (escolhe → entra no próximo nível → volta)
— para **mudar configurações** do desktop sem editar arquivo e recarregar na
mão. A mesma casca serviria para paleta/tema, layout, monitores, atalhos, perfil
de energia, módulos da barra etc.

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
