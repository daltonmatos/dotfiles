# p-08. Jira — leitura, vínculos e subtarefas

## Leitura de uma issue pelo MCP

- **O `view` importa:** `compact` (varredura) · `evidence` (detalhe) · **`full`** (completo).
  O **`compact` NÃO devolve `issuelinks`** — para **ver ou confirmar vínculos**, use
  **`view: "full"`** (ou peça `fields: ["issuelinks"]` junto). Sem isso a leitura dá
  **falso negativo** — "sem links" quando o link existe.
- **Logo após um write**, o campo pode vir **vazio** (índice atrasado) → confirmar por uma
  query mais ampla antes de concluir (p-06).
- Para **"é filho de X?"**, a fonte é o **JQL** (`issue in linkedIssues("X", "is a parent of")`),
  não o campo da issue.

## Subtarefas

- **Subtarefa**: usar `issueTypeName: "Subtarefa"`, assignee = o Dalton, prioridade
  **Baixa**; criar **enxuto** e **enriquecer via edição**; componentes/projeto são
  **herdados do pai**.
- **Sessão do MCP expira (~1h)** → refazer o auth quando cair.
- **Sempre mostrar o texto e pedir OK antes de escrever no Jira** (p-01).
