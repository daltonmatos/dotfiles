---
name: opencode-instructions-setup
description: Como o opencode carrega as regras e o AGENTS.md num setup novo — o valor exato do campo instructions (o glob aninhado dos buckets) e a diferença entre instructions e AGENTS.md.
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, config, instructions, agents, setup, dotfiles]
updated: 2026-12-04
---

# opencode: carregar as regras (`instructions`) e o `AGENTS.md`

## O `AGENTS.md` **não** vai no `opencode.json`
Ele é carregado **por convenção**, não por config: o global é
`~/.config/opencode/AGENTS.md` (e, por projeto, cada `AGENTS.md` do diretório até a home).
Então **não** precisa declarar nada pra ele valer.

O `instructions` serve para os **outros** arquivos — aqui, as regras.

## O valor exato do `instructions`
```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "instructions": [
    "~/.config/opencode/rules/*/*.md"
  ]
}
```

- **Um glob só, aninhado** (`*/*.md`) — cobre os **dois buckets** (`rules/personal/` e
  `rules/work/`) sem listar cada um.
- `~` é resolvido da home.
- **Aceita aninhado e atravessa symlink** de diretório (verificado): os buckets são
  symlinks pros repos dotfiles, e os arquivos carregam normalmente.
- **Glob que não casa é ignorado** → o **mesmo** `opencode.json` serve na máquina pessoal
  (onde `rules/work/` não existe) e na de trabalho.

### A pegadinha
`rules/*.md` (**plano**) **não** pega os buckets — tem que ser `rules/*/*.md`. Se as regras
"sumirem" depois de reorganizar em buckets, é isso.

## Validar
```sh
python3 -m json.tool ~/.config/opencode/opencode.json >/dev/null && echo OK
```
O opencode **recarrega sozinho** ao salvar o config — não precisa reiniciar.

## O resto do config
`provider`, `model` e `mcp` variam por máquina (endpoints internos) e são **gerados por
ferramenta** — não fazem parte desta receita. O `cli.json` (preferências do TUI) é
**separado** do `opencode.json`.

## Ver também
- **Sistema de memória** (buckets, versionamento, `visibility`): `opencode-memory-system.md`.
