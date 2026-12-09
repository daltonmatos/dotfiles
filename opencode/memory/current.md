# Frentes ativas — pessoal

> Atualizado: 2026-12-09

- **opencode-memory-system** — Sistema de memória do opencode · **ativo** (projeto).
  - Passo atual: sistema estável — 5 tipos (`card`/`projeto`/`ideia`/`watch`/`daily`), regras `p-13`/`p-14`, plano de card como arquivo (`plans/card/<KEY>.md` + `<KEY>/`), skills versionadas (links `~/.config/opencode/skills/{personal,work}` OK; só a `keyvault-secret-migrator` no `work`) e o `AGENTS.md` reorgado (`8d55234`: índice das regras → `README.md`).
  - Próximo passo: **(a)** decidir a **reorg da seção `## Memórias` do `AGENTS.md`** (~6 KB, hoje a maior parte do arquivo): ela **não** é redundante (o doc do sistema **não** é injetado), mas **duplica** o `opencode-memory-system.md` — manter no `AGENTS.md` ou **enxugar pra um resumo + ponteiro**; **(b)** `## Futuro` do doc — tipos `task`/`decisao`/`estudo` (só com dor), revisar as pastas `memory/` antigas do Claude (ainda em `~/.claude/projects/*/memory`), agentes versionados (quando houver caso) e shard dos `watches/` se crescer.
  - Fonte: `memory/personal/conhecimento/opencode-memory-system.md`.
  - Último commit/PR: `8d55234` (reorg do `AGENTS.md` + `p-11`); antes: `914268f` (watch `slack-channel`), `dbbe253` (p-14), `cb1d595` (ideia de tamanho de PR), e a migração dos planos de card para `<KEY>.md`.
