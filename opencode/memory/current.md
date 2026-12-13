# Frentes ativas — pessoal

> Atualizado: 2026-12-12

- **opencode-memory-system** — Sistema de memória do opencode · **ativo** (projeto).
  - Passo atual: sistema estável — 5 tipos (`card`/`projeto`/`ideia`/`watch`/`daily`), regras `p-13`/`p-14`, plano de card como arquivo (`plans/card/<KEY>.md` + `<KEY>/`), skills versionadas (links `~/.config/opencode/skills/{personal,work}` OK; só a `keyvault-secret-migrator` no `work`) e o `AGENTS.md` reorgado (`8d55234`: índice das regras → `README.md`).
  - Próximo passo: **(a)** decidir a **reorg da seção `## Memórias` do `AGENTS.md`** (~6 KB, hoje a maior parte do arquivo): ela **não** é redundante (o doc do sistema **não** é injetado), mas **duplica** o `opencode-memory-system.md` — manter no `AGENTS.md` ou **enxugar pra um resumo + ponteiro**; **(b)** `## Futuro` do doc — tipos `task`/`decisao`/`estudo` (só com dor), revisar as pastas `memory/` antigas do Claude (ainda em `~/.claude/projects/*/memory`), agentes versionados (quando houver caso) e shard dos `watches/` se crescer.
  - Fonte: `memory/personal/conhecimento/opencode-memory-system.md`.
  - Último commit/PR: `8d55234` (reorg do `AGENTS.md` + `p-11`); antes: `914268f` (watch `slack-channel`), `dbbe253` (p-14), `cb1d595` (ideia de tamanho de PR), e a migração dos planos de card para `<KEY>.md`.

- **regolith-i3-no-ubuntu** — Regolith (i3) no Ubuntu 26.04 (X11) · **ativo** (projeto).
  - Passo atual: **rodando no Regolith 3.5 (X11)**, dotfiles commitado e **push feito** (`3145df6`). Fechados: `zshenv` (cargo condicional), terminal (`xfce4-terminal`, ptyxis saía na hora), barra do Regolith (pacote `regolith-i3-i3xrocks` removido — `super+i`/`mode hide` reabriam o problema), `$mod+v` duplicado, `mic-volume.sh` (`pacmd`→`pactl`), notificações (`xfce4-notifyd` no lugar do dunst sem tema, via override de D-Bus + mask do dunst), screenshot (`flameshot` no `Print`), launchers rofi (`super+space`/`super+r` apps/`super+e` PATH/`super+p`; ilia apps → `super+F12`, resize mode → `super+u`) e browser (`super+Shift+Return`). Polybar: glifos mortos trocados (0 drops no log), fone com `md-headphones_off` (`U+F07CE` — o `U+F02CD` era `headphones_settings`), bateria do BT lida do `bluetoothctl info`, sinal de carregando do mouse (`U+F1425`, só com `BatteryStatus.CHARGING`), `interval` do mouse em 120s, **system tray desligada** (os ícones coloridos eram `solaar` + `nm-applet`) e `solaar` sem autostart (~100 MB a menos). Teclado: `super+m` cicla os layouts do gsettings (`us+alt-intl`/`de`); `super+k` é do Regolith (`super+h/j/k/l` = foco). Workspaces: `super+comma` (próximo livre), `super+shift+comma` (manda e fica) e `super+alt+comma` (manda e acompanha); `super+v` (split vertical) neutralizado no `Xresources` com `F35`. Scratchpad: `super+ctrl+m` (manda) e `super+ctrl+a` (mostra/esconde) — as teclas antigas (`super+shift+minus`/`super+shift+Return`) foram para gaps e browser. Cliques na barra mostram detalhes (`module-detail.sh` → notificação): cpu, memória, bateria, wi-fi e relógio no esquerdo; áudio e mic no direito.
  - Próximo passo: **BUG do `apt-updates`** (voltou a mostrar 17 em vez de 0 — provável *phased* de novo; depois, a pedido do Dalton); validar o brilho com a tampa aberta (o `intel_backlight` estava em 0); **Bambu — staleness** (dar validade ao dado quando a impressora cai no meio; o módulo fica com o último texto) e a alternativa ao hover inexistente da polybar (`click-*`); se surgirem mais pontos, a rotina está nas 3ª/4ª rodadas do plano. Runbook reestruturado (pré-voo + matriz). Máquina do trabalho (24.04, Regolith 3.4, Chrome deb): doc novo validado pelo agente e **upgrade para 3.5 rodando** (simulação: 0 remoções). Faltando: remover i3xrocks, instalar dracula + xfce4-notifyd/flameshot/iw, `dotbot`, logout/X11, `Xresources.d/machine` e o checklist do §10.
  - Fonte: `memory/personal/plans/projeto/regolith-i3-no-ubuntu.md`.
  - Último commit/PR: `cd4defa` (rename do projeto + handoff na memória); antes `6a97eec` (carry em `super+alt+comma`, `split_v` com `F35`), `2db009a`/`9a97ce7`/`fcbd426` (Bambu + órfãos do reload), `6529d33` (bateria). **push feito** (`origin/master` = `3145df6`).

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
