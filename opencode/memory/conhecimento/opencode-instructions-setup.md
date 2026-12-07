---
name: opencode-instructions-setup
description: Como o opencode carrega as regras e o AGENTS.md num setup novo — o arquivo de config (opencode.json ou .jsonc), o valor exato do campo instructions (o glob aninhado dos buckets, sempre com ~/) e a diferença entre instructions e AGENTS.md.
type: knowledge
visibility: public
repos: []
cards: []
tags: [opencode, config, instructions, agents, setup, dotfiles]
updated: 2026-12-06
---

# opencode: carregar as regras (`instructions`) e o `AGENTS.md`

## O arquivo pode ser `.json` ou `.jsonc`
O config global fica em `~/.config/opencode/` e vale com **qualquer** das duas extensões:
`opencode.json` **ou** `opencode.jsonc` (JSONC = JSON com comentário). Nesta máquina é
`opencode.jsonc`. **Não** precisa renomear nem manter os dois — um arquivo só, em
qualquer das extensões. O mesmo vale para o config de projeto: `opencode.json(c)` ou
`.opencode/opencode.json(c)`.

## O `AGENTS.md` **não** vai no `opencode.json(c)`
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
- **Glob que não casa é ignorado** → o **mesmo** `opencode.json(c)` serve na máquina pessoal
  (onde `rules/work/` não existe) e na de trabalho.

### A pegadinha
`rules/*.md` (**plano**) **não** pega os buckets — tem que ser `rules/*/*.md`. Se as regras
"sumirem" depois de reorganizar em buckets, é isso.

### A pegadinha do path relativo (custou as regras sumirem)
Glob **relativo** (`"rules/*/*.md"`) **não** é resolvido do diretório do config: ele é
procurado em **cada diretório do workspace até o project root**. Numa sessão aberta em
`~` — ou dentro de qualquer repo — isso casa **nada**, e o opencode **ignora em silêncio**
(sem erro, sem aviso). Só resolve contra o config global com
`OPENCODE_DISABLE_PROJECT_CONFIG=1` ou quando o workspace está **fora** do projeto.

Por isso o valor **tem** que ser `~/.config/opencode/rules/*/*.md`: `~/` é resolvido da
home, de qualquer workspace. Foi o que aconteceu em 2026-12-06 — o config tinha
`"rules/*/*.md"` e nenhuma regra entrava.

## Validar
```sh
# o config é opencode.json OU opencode.jsonc — confira qual existe
ls ~/.config/opencode/opencode.json*
python3 -m json.tool ~/.config/opencode/opencode.jsonc >/dev/null && echo OK

# e confirme que o glob casa arquivos de verdade
ls ~/.config/opencode/rules/*/*.md
```
Se o arquivo tiver comentário, o `json.tool` reclama — é esperado num `.jsonc`.
O opencode **recarrega sozinho** ao salvar o config — não precisa reiniciar.

## O resto do config
`provider`, `model` e `mcp` variam por máquina (endpoints internos) e são **gerados por
ferramenta** — não fazem parte desta receita. O `cli.json` (preferências do TUI) é
**separado** do `opencode.json(c)`.

## Ver também
- **Sistema de memória** (buckets, versionamento, `visibility`): `opencode-memory-system.md`.
