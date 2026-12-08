# p-05. Git worktrees

- Trabalhar em **worktrees**, não no checkout principal (que roda Docker/e2e).
- **Layout — a worktree mora DENTRO do container:** o repo vive num container `<repo>/`
  **sem** `.git`; o `<repo>/main/` é o checkout principal (é ele que tem o `.git`) e
  **toda** worktree é **irmã de `main` dentro do container**: `<repo>/<card-key>/`
  (ex.: `meu-repo/PRJ-123`) ou `<repo>/pr<N>/`. **Nunca** `<repo>-<card-key>/` (irmã do
  container) nem solta fora dele.
- **Worktree fora do container é legado** (criada antes da normalização): ao mexer nela,
  **mover pra dentro** com `git worktree move <antigo> <repo>/<card-key>` e ajustar os
  ponteiros que a citavam (planos/conhecimentos).
- Se o repo vier como clone **flat** (conteúdo + `.git` direto em `<repo>/`), **avisar e
  pedir o OK antes** de normalizar: `mv <repo> <repo>.tmp && mkdir <repo> && mv <repo>.tmp
  <repo>/main` (e deixar o principal na branch default).
- **Antes de criar a worktree, atualizar as branches locais**: a base sai de
  `origin/<branch>`, nunca do `main`/`develop` local. `git fetch origin`; se o clone
  for **single-branch**, buscar a base na mão —
  `git fetch origin '<branch>:refs/remotes/origin/<branch>'`. Um `main`/`develop`
  local velho gera PR com conflito (`mergeable: CONFLICTING`) — e o GitHub **não roda
  nenhum workflow** de `pull_request` num PR com conflito (nem lint nem preview).
  Conferir o `mergeable` logo depois de abrir o PR.
- Branch oficial de um PR é a **remota** (conferir `ahead/behind` antes). O rebase dos PRs
  empilhados pode ser feito **pelo agente** (avisando antes e com o OK — ver `p-02`) ou pelo
  Dalton pela UI do GitHub.
- Em worktree, `go build` precisa de `-buildvcs=false`. Nunca `gofmt -w` em
  diretório inteiro (só nos arquivos tocados).
