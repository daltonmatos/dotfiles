---
name: regolith-i3-nao-funciona
description: Regolith (i3) não sobe/atende nesta máquina; hoje uso GNOME. Investigar quando retomar.
type: plan
cards: []
repos: [dotfiles]
tags: [regolith, i3, desktop, ubuntu, dotfiles]
updated: 2026-12-09
status: pausado
---

# Regolith (i3) não funciona nesta máquina

## Objetivo
Fazer o regolith (i3) funcionar nesta máquina. Hoje **desisti e uso o GNOME**.

## Situação
- **Máquina:** Ubuntu 24.04.5 LTS (noble); regolith **v3.4** (repo `archive.regolith-desktop.com/ubuntu/stable noble v3.4`), `regolith-desktop 4.10.0-1regolith-noble`.
- **Sessões disponíveis** (`/usr/share/xsessions/`): `i3.desktop`, `i3-with-shmlog.desktop`, `regolith-x11.desktop`.
- **Sintomas: não anotados na época** — não lembro os detalhes; sei que **desisti** e estou no GNOME desde então.
- **Configs:** `~/.config/regolith3` → `i3/regolith/` (dotfiles); i3 puro usa `~/.i3` → `i3/` (dotfiles).

## Pistas
- No **working tree** do `~/.dotfiles` há um **teste local não commitado**: 6 `exec` comentados em `i3/config` (`picom`, `check-dunst.sh`, `enable-touch-click.sh`, `xset -b`, mute via `pactl`, `setxkbmap.sh`) — parte da tentativa de subir. **Não commitar** (é debug).
- `dunst` não está no PATH (o script `i3/scripts/check-dunst.sh` existe).

## Próximo passo
- **Reproduzir do zero** (logar na sessão `regolith-x11`), capturar o erro (`~/.xsession-errors`, log do i3/X, `journalctl` do gdm/sessão) e diagnosticar — a memória dos sintomas se perdeu.

## Links
- (nenhum ainda)
