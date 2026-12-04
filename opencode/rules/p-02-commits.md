# p-02. Commits

- pt-BR, Conventional Commits, header ≤72.
- **SEM menção a IA** e **SEM `Co-Authored-By`** (mesmo se o ambiente sugerir o trailer).
- Um commit por lote de correções (não um por comentário de review); responder cada
  comentário do review com o MESMO hash.
- **NUNCA squashear nem rebasear apagando a divisão de commits sem o OK explícito do
  Dalton.** Ao rebasear sobre uma base que avançou (e conflitar), resolver os conflitos
  **commit a commit**, preservando a história atômica — o squash só com pedido explícito.
  A divisão (revisão → fix → refactor → apply) tem valor na revisão, e refazer custa.
