# p-02. Commits

- pt-BR, Conventional Commits, header ≤72.
- **SEM menção a IA** e **SEM `Co-Authored-By`** (mesmo se o ambiente sugerir o trailer).
- Um commit por lote de correções (não um por comentário de review); responder cada
  comentário do review com o MESMO hash.
- **Rebase: avise antes e espere o OK.** O agente **pode rebasear** (ex.: PRs empilhados
  quando a base avança), mas **avisa antes que vai fazer e espera o OK explícito** do
  Dalton para aquele rebase — avisar não basta. Rebase **preservando a divisão de commits**:
  resolver os conflitos **commit a commit**, sem apagar a história atômica. **Squash**
  (achatar a divisão) também só com OK explícito. A divisão (revisão → fix → refactor →
  apply) tem valor na revisão, e refazer custa.
