---
name: migrar-dotfiles-master-para-main
description: Migrar o branch principal do dotfiles pessoal de master para main de forma suave, sem impactos nas máquinas onde ele é usado.
type: idea
cards: []
repos: [dotfiles]
tags: [dotfiles, git, branches, migracao]
updated: 2026-12-18
---

# Migrar o dotfiles pessoal de `master` para `main`

## O que é

Trocar o branch principal do repo `daltonmatos/dotfiles` (em `~/.dotfiles`) de
`master` para `main` — atualizando GitHub (default branch), os clones nas duas
máquinas (pessoal e do trabalho) e qualquer referência — de forma **suave**, sem
quebrar `git pull`, tracking ou symlinks de uma máquina para outra.

## Por que pode valer

- Padronizar o nome do branch principal (`main`) com o resto dos repos.
- Evitar que uma migração feita "na força" deixe uma máquina com `master` local e
  outra com `main` remoto, ou quebre o tracking do branch.

## Pontos a cuidar (hipóteses para checar na hora)

- **GitHub:** criar `main` no commit atual de `master`, trocar o default branch e só
  depois aposentar/remover `master` (ou mantê-lo por um período); o remoto é SSH
  (`git@github.com:daltonmatos/dotfiles.git`).
- **Clones nas máquinas:** a máquina do trabalho também tem clone do dotfiles —
  fazer `git fetch origin`, alinhar/criar `main` rastreando `origin/main`, sem perder
  commits/untracked locais.
- **Referências:** o grep no repo só achou URLs de scripts de terceiros e `branch`
  do `lazy-lock.json` (outros repos), mas conferir de novo antes.
- **Branches locais antigas:** `vitrine/hugo-coder`, `post/annepro2-bluetooth` etc.
  ficam como estão; a troca é só do branch principal.

## Gatilho para retomar

Quando houver vontade de padronizar o nome do branch (ou se o GitHub/alguma
ferramenta reclamar de `master`); aproveitar uma janela em que as duas máquinas
estejam com o working tree limpo e possam fazer `git fetch`/`pull` sem pressa.
