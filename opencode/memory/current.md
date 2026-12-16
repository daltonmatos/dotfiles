# Frentes ativas — pessoal

> Atualizado: 2026-12-15

- **opencode-memory-system** — Sistema de memória do opencode · **ativo** (projeto).
  - Passo atual: sistema estável — 5 tipos (`card`/`projeto`/`ideia`/`watch`/`daily`), regras `p-13`/`p-14`, plano de card como arquivo (`plans/card/<KEY>.md` + `<KEY>/`), skills versionadas (links `~/.config/opencode/skills/{personal,work}` OK; só a `keyvault-secret-migrator` no `work`) e o `AGENTS.md` reorgado (`8d55234`: índice das regras → `README.md`).
  - Próximo passo: **(a)** decidir a **reorg da seção `## Memórias` do `AGENTS.md`** (~6 KB, hoje a maior parte do arquivo): ela **não** é redundante (o doc do sistema **não** é injetado), mas **duplica** o `opencode-memory-system.md` — manter no `AGENTS.md` ou **enxugar pra um resumo + ponteiro**; **(b)** `## Futuro` do doc — tipos `task`/`decisao`/`estudo` (só com dor), revisar as pastas `memory/` antigas do Claude (ainda em `~/.claude/projects/*/memory`), agentes versionados (quando houver caso) e shard dos `watches/` se crescer.
  - Fonte: `memory/personal/conhecimento/opencode-memory-system.md`.
  - Último commit/PR: `8d55234` (reorg do `AGENTS.md` + `p-11`); antes: `914268f` (watch `slack-channel`), `dbbe253` (p-14), `cb1d595` (ideia de tamanho de PR), e a migração dos planos de card para `<KEY>.md`.

- **regolith-i3-no-ubuntu** — Regolith (i3) no Ubuntu 26.04 (X11) · **ativo** (projeto).
  - Passo atual: **setup fechado nas duas máquinas**, `origin/master` = `e89bd58` + o commit da 21ª rodada (**push feito**; working tree limpo, só os untracked antigos de `fonts/` e `__pycache__/`). Máquina do trabalho (24.04, 3.5): sessão X11 estável (`unset NOTIFY_SOCKET` no reload da polybar — o laço era o `STOPPING=1` do `systemctl`), falcon-sensor + Netskope de pé, 12 looks (ativo **ayu-dark**), módulo do Netskope, ícone do wired, **Bambu no ar** (`mosquitto-clients`, `printer.env` + `bbl-ca.pem`) e o cartão com **retentativa** para a conexão MQTT recusada (~1 em 10; `dd9d0e2`), reboot de 15/12 validado. Máquina pessoal (26.04, 3.5): pull `62734d6`..`29cf1b7` (22 commits) + `dd9d0e2`..`e89bd58` (4) em 2026-12-15, `fc-cache -f ~/.fonts`, symlink legado `~/.Xresources` removido, 10 looks instalados (12 no total) e `regolith-look refresh` aplicado (look **ayu-dark**, underline `#73B8FF`, wallpaper/lockscreen no gsettings, GTK `Ayu-Dark`, ícones `Arc`, `wm.binding.reboot: F34`, polybar recarregada 1); BT validado (mouse 85%, teclado 100%, headset desconectado), Netskope calado. `origin` já era SSH. **16/12: o resize mode voltou pro "r"** — `super+shift+r` (`wm.binding.resize_mode`), com o "Refresh Session" indo para `super+alt+r` e o `super+e` (`rofi -show run`, binários do PATH) removido. Aplicada e validada também na máquina pessoal em 16/12 (`xrdb` com `Shift+r`/`Mod1+r`, `gsettings` do `Print` zerado + daemon reiniciado, `super+shift+r` → `Resize Mode`, `super+e` sem bind, `Print` → flameshot, `super+alt+r` → refresh; i3 e polybar = 1).
  - Próximo passo: **Picom** (decidir se o dotfiles assume o `picom.conf` do look ou se o `picom/` sai); validar o brilho com a tampa aberta; **Bambu — staleness** (dar validade ao dado quando a impressora cai no meio); e a alternativa ao hover inexistente da polybar (`click-*`).
  - Fonte: `memory/personal/plans/projeto/regolith-i3-no-ubuntu.md`.
  - Último commit/PR: `9267629` (o `Print` do flameshot — o grab do gnome-flashback; o comentário no config é `141e7f7`; antes `0ea59d4` o resize no `super+shift+r` com o código `bf273a9`, `e89bd58` a Bambu no ar e a conexão MQTT recusada, `e7a8e86`, `4113b44`, `dd9d0e2`, `29cf1b7` o harness e `a42df4e`/`ec7dae7` a 20ª rodada + Netskope; antes `795d171` o look → ayu-dark, `1f07530` o wired, `ddb4615` o powermenu e `8437f7c` o rollback; antes `67226ae`..`12e73c7` dos nomes de BT); **push feito** (até este commit).

- **modernizar-blog-daltonmatos** — daltonmatos.com: Hugo + tema atualizados · **ativo** (projeto).
  - Passo atual: **publicado** — hugo-coder + Hugo 0.154, dark, paleta Monokai e o post do Anne Pro 2 no ar (`ee471c6`; Pages build OK).
  - Próximo passo: só o build via **GitHub Actions** (projeto `blog-build-github-actions`); `docs/` limpo e **publicado** (`9d6b183`, 199→155 arquivos, CNAME em `static/`, aliases das URLs antigas).
  - Fonte: `memory/personal/plans/projeto/modernizar-blog-daltonmatos.md`.
  - Último commit/PR: `9d6b183 docs: limpa o diretório docs` (push feito; Pages built).

- **blog-build-github-actions** — publicar o daltonmatos.com via GitHub Actions · **ativo** (projeto).
  - Passo atual: projeto criado; hoje o Pages é legacy (`master`/`docs`) e o `docs/` é commitado na mão. O tema (`hugo-coder`, commit `c83ad86`) é gitignored e precisa ser clonado/pinado no CI.
  - Próximo passo: decidir artifact × branch para o Pages, como o tema entra no CI (vendor × clone pinado × módulo) e a versão do Hugo; depois protótipo do workflow com `workflow_dispatch` e validação das URLs.
  - Fonte: `memory/personal/plans/projeto/blog-build-github-actions.md`.
  - Último commit/PR: — (sem commits ainda).

- **serie-blog-manifest-tf** — série de posts sobre o manifest.tf · **ativo** (projeto).
  - Passo atual: plano criado; arco de 8 posts proposto (problema → CRD/schema → HCL lendo/validando/agrupando → recursão por tipo → validação → versionamento sem recriar infra → testes → lições).
  - Próximo passo: Dalton validar o arco e a taxonomia da série no Hugo (tag × `series` nativa); depois escrever o post 1.
  - Fonte: `memory/personal/plans/projeto/serie-blog-manifest-tf.md`.
  - Último commit/PR: — (sem commits ainda).
