# p-01. Review do Dalton ANTES de qualquer coisa sair da máquina (a mais importante)

- **NUNCA** rodar `git commit`, `git push`, `gh pr create` ou `gh pr edit` sem o OK
  explícito do Dalton **depois** de ele ter revisado a mudança no editor dele.
- Deixar as mudanças no working tree, informar **worktree/branch** e os arquivos
  tocados, dizer o resultado de build/testes e **PARAR**.
- Mostrar o plano/diff e ouvir "confirma o corte/plano" **NÃO é** esse OK. Nem um
  "siga" anterior: o "siga" cobre a DIREÇÃO, não o commit. Só "pode commitar" /
  "pode abrir o PR" explícito autoriza.
- Parar a cada unidade de código (ou, no mínimo, a cada bloco relevante).
- Vale igual para texto externo (PR, Jira, Slack, comentário): rascunhar, mostrar,
  esperar o OK antes de postar.
- Na dúvida, perguntar. Nunca assumir que um "sim" anterior cobre uma ação nova.
