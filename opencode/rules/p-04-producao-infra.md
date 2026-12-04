# p-04. Produção / infraestrutura real — sempre pedir OK antes

- **NUNCA** rodar `kubectl`/acesso direto a cluster real (produção, staging, qualquer
  ambiente real), **nem para leitura**, sem descrever o comando exato e esperar OK.
- APIs internas (ArgoCD via REST): mostrar a request antes de chamadas de
  escrita (POST/PATCH).
