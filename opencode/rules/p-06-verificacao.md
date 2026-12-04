# p-06. Verificação

- Resultado de workflow do Temporal: pela **API/CLI** (fonte da verdade), não por log
  de shell.
- `curl` sempre com `--max-time`; **nunca** `until ... curl | grep`.
- Um GET 404/vazio logo após um write pode ser índice atrasado, não ausência —
  confirmar por uma query mais ampla antes de concluir.
