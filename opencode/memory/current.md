# Frentes ativas — pessoal

> Atualizado: 2026-12-10

- **opencode-memory-system** — Sistema de memória do opencode · **ativo** (projeto).
  - Passo atual: sistema estável — 5 tipos (`card`/`projeto`/`ideia`/`watch`/`daily`), regras `p-13`/`p-14`, plano de card como arquivo (`plans/card/<KEY>.md` + `<KEY>/`), skills versionadas (links `~/.config/opencode/skills/{personal,work}` OK; só a `keyvault-secret-migrator` no `work`) e o `AGENTS.md` reorgado (`8d55234`: índice das regras → `README.md`).
  - Próximo passo: **(a)** decidir a **reorg da seção `## Memórias` do `AGENTS.md`** (~6 KB, hoje a maior parte do arquivo): ela **não** é redundante (o doc do sistema **não** é injetado), mas **duplica** o `opencode-memory-system.md` — manter no `AGENTS.md` ou **enxugar pra um resumo + ponteiro**; **(b)** `## Futuro` do doc — tipos `task`/`decisao`/`estudo` (só com dor), revisar as pastas `memory/` antigas do Claude (ainda em `~/.claude/projects/*/memory`), agentes versionados (quando houver caso) e shard dos `watches/` se crescer.
  - Fonte: `memory/personal/conhecimento/opencode-memory-system.md`.
  - Último commit/PR: `8d55234` (reorg do `AGENTS.md` + `p-11`); antes: `914268f` (watch `slack-channel`), `dbbe253` (p-14), `cb1d595` (ideia de tamanho de PR), e a migração dos planos de card para `<KEY>.md`.

- **regolith-i3-nao-funciona** — Regolith (i3) não sobe/atende nesta máquina · **ativo** (projeto).
  - Passo atual: **rodando no Regolith 3.5 (X11)**. Fechados: `zshenv` (cargo condicional), terminal (`xfce4-terminal`, ptyxis saía na hora), barra do Regolith (pacote `regolith-i3-i3xrocks` removido — `super+i`/`mode hide` reabriam o problema), `$mod+v` duplicado, `mic-volume.sh` (`pacmd`→`pactl`), notificações (`xfce4-notifyd` no lugar do dunst sem tema, via override de D-Bus + mask do dunst), screenshot (`flameshot` no `Print`), launchers rofi (`super+space`/`super+r`/`super+p`; ilia apps → `super+F12`, resize mode → `super+u`) e browser (`super+Shift+Return`). Polybar: glifos mortos trocados (0 drops no log), ícones de fone/mouse/teclado com par conectado/desconectado, `printf` sem `\n` do `bt-device-status.sh`, `interval` do mouse (solaar ~7 s), typos de cor e interfaces por `WIFI_INTERFACE`/`WIRED_INTERFACE` (detecção no `i3-polybar-reload.sh`). Teclado: `super+m` cicla os layouts do gsettings (`us+alt-intl`/`de`) e a barra mostra `us`/`de`.
  - Próximo passo: Dalton validar os ícones BT nos dois estados; ver brilho (tampa aberta); runbook de instalação escrito em `regolith-install-quicknotes.md` (handoff para a máquina do trabalho). Commits feitos (6 + 3 de docs), sem push.
  - Fonte: `memory/personal/plans/projeto/regolith-i3-nao-funciona.md`.
  - Último commit/PR: — (só mudanças locais na memória, sem commit).
