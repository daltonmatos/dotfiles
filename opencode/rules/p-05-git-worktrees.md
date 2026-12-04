# p-05. Git worktrees

- Trabalhar em **worktrees**, não no checkout principal (que roda Docker/e2e).
- Layout: `<repo>/main` (principal) + `<repo>/pr<N>` (uma por PR).
- **Container × principal:** o repo vive num container `<repo>/` **sem** `.git`; o
  `<repo>/main/` é o checkout principal (é ele que tem o `.git`) e as worktrees são
  **irmãs de `main`** no mesmo container. Se o repo vier como clone **flat** (conteúdo
  + `.git` direto em `<repo>/`), **avisar e pedir o OK antes** de normalizar:
  `mv <repo> <repo>.tmp && mkdir <repo> && mv <repo>.tmp <repo>/main` (e deixar o
  principal na branch default). Nomear a worktree pela **card-key** (`<repo>/PRJ-123`)
  ou `pr<N>`.
- **Antes de criar a worktree, atualizar as branches locais**: a base sai de
  `origin/<branch>`, nunca do `main`/`develop` local. `git fetch origin`; se o clone
  for **single-branch**, buscar a base na mão —
  `git fetch origin '<branch>:refs/remotes/origin/<branch>'`. Um `main`/`develop`
  local velho gera PR com conflito (`mergeable: CONFLICTING`) — e o GitHub **não roda
  nenhum workflow** de `pull_request` num PR com conflito (nem lint nem preview).
  Conferir o `mergeable` logo depois de abrir o PR.
- Branch oficial de um PR é a **remota** (conferir `ahead/behind` antes); o Dalton
  rebaseia os PRs empilhados pela UI do GitHub.
- Em worktree, `go build` precisa de `-buildvcs=false`. Nunca `gofmt -w` em
  diretório inteiro (só nos arquivos tocados).
