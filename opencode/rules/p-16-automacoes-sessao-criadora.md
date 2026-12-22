# p-16. Automações do opencode — não usar como lembrete entre sessões

- **NUNCA** criar uma automação do opencode (`tools.automation.create`) para lembrar, pingar ou
  checar algo recorrente: o retorno (`send`) **só chega à sessão que criou a automação**. Como
  cada dia abre-se uma sessão nova, ninguém recebe o retorno e a automação não é efetiva.
- **Anotar o compromisso na memória**, com a **data de retorno explícita** (ex.: "retornar em
  29/12/2026"):
  - no **watch** do item (`last_seen_ts`/`last_checked` + nota no corpo);
  - no **`current.md`** (`Próximo passo`);
  - na **daily** do dia.
- Na data marcada, procurar esses compromissos (ex.: `grep` de "retornar em" em
  `memory/*/watches/*.md` e nos `current.md`).
- Se uma automação já tiver sido criada para isso, **removê-la** (`tools.automation.delete`).
- Uma automação com ação fixa (ex.: chamar um MCP direto) até roda, mas não acorda o agente
  numa sessão nova nem substitui a memória — e ações externas (Slack/Jira/PR) continuam
  exigindo o OK do Dalton (p-01/p-11).

Detalhe: `memory/personal/conhecimento/automacoes-opencode-sessao-criadora.md`.
