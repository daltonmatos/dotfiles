---
name: blog-build-github-actions
description: Construir e publicar o daltonmatos.com pelo GitHub Actions, sem commitar o docs/ à mão.
type: plan
cards: []
repos: [daltonmatos.com]
tags: [blog, hugo, github-actions, github-pages, ci]
updated: 2026-12-12
status: ativo
---

# Publicar o blog via GitHub Actions

## Objetivo

Parar de gerar/commitar o `docs/` na mão: o **GitHub Actions** roda o `hugo` e
publica o site no GitHub Pages. Um push na `master` (ou um
`workflow_dispatch`) vira deploy.

## Contexto (2026-12-12)

- Repo: `daltonmatos/daltonmatos.com`, branch `master`.
- Hoje o Pages é **legacy**: source `master` / diretório `docs/`; o site gerado
  (3,1 MB) é commitado a cada publicação (último: `ee471c6`).
- Hugo: **extended 0.154.5** (apt do Ubuntu 26.04). Precisa de versão pinada no
  CI.
- Tema: **hugo-coder** no commit `c83ad86` (2026-11-14), **gitignored** —
  o build depende de clone local (documentado no README). No CI isso precisa ser
  resolvido (clone pinado, vendor ou Hugo Modules).
- Permalinks `posts: /:year/:month/:slug/` (slug pelo título) e `RemovePathAccents`
  precisam ser preservados; URLs antigas não podem quebrar.

## Decisões em aberto

1. **Fonte do Pages**: build via **Actions artifact** (`actions/deploy-pages`) ×
   branch `gh-pages` publicada por action. Recomendado: artifact (sem branch de
   artefato).
2. **Tema no CI**: (a) `git clone` + checkout do commit pinado no workflow (mais
   simples, depende de rede/GitHub), (b) **vendorar** o tema no repo (build
   hermético, +tamanho), (c) Hugo Modules (precisa de Go no CI).
3. **Destino do `docs/`**: parar de commitar (remover do repo) × manter como
   fallback. Se removar, o Pages muda para Actions e o histórico do `docs/` some
   do repo.
4. **Hugo no CI**: `peaceiris/actions-hugo` × binário oficial × container. Pin da
   versão + cache.
5. **Preview**: rodar `hugo --minify` em PR (só build, sem deploy) × publicar
   preview em subdomínio.
6. **Limpeza**: `--cleanDestinationDir` (hoje o `docs/` mantém páginas velhas,
   inclusive a duplicata com acento) e o `static/css/syntax.css` morto.

## Tarefas

- [ ] decidir artifact × branch e o destino do `docs/`;
- [ ] decidir como o tema entra no CI e vendorar/pinar;
- [ ] protótipo do workflow (`ci/pages-actions`): checkout, Hugo pinado, build,
      upload do artifact e deploy no Pages;
- [ ] validar URLs (post do Anne Pro 2, tags, RSS, sitemap) no site publicado;
- [ ] rodar em `workflow_dispatch` antes de trocar a fonte do Pages;
- [ ] trocar a fonte do Pages e remover o commit manual do `docs/`;
- [ ] atualizar o README (deploy via Actions, versão do Hugo, tema);
- [ ] opcional: build-only em PR.

## Próximo passo

Prototipar o workflow numa branch com `workflow_dispatch` (artifact +
`actions/deploy-pages`), usando o tema clonado no commit `c83ad86`, e validar as
URLs antes de trocar a fonte do Pages.

## Links

- Repo: `~/src/daltonmatos.com` (GitHub `daltonmatos/daltonmatos.com`)
- Hugo: https://gohugo.io/hosting-and-deployment/hosting-on-github/
- `actions/deploy-pages`: https://github.com/actions/deploy-pages
- `peaceiris/actions-hugo`: https://github.com/peaceiris/actions-hugo

## Notas

- A decisão **não** bloqueia novos posts: dá para continuar publicando com
  `hugo` + commit do `docs/` até o workflow estar validado.
- O tema hoje é gitignored; o README manda clonar no commit `c83ad86`. O CI
  precisa da mesma garantia de versão.
- O `docs/` atual tem páginas velhas (duplicata com acento, tags antigas) que
  referenciam o `static/css/syntax.css`; limpar o destino muda isso.
