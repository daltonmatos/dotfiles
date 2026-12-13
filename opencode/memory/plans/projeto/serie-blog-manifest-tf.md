---
name: serie-blog-manifest-tf
description: Série de posts no daltonmatos.com sobre o manifest.tf — motor de automações Terraform com interface YAML inspirada no Kubernetes.
type: plan
cards: []
repos: [manifest.tf, daltonmatos.com]
tags: [blog, manifest-tf, terraform, yaml, kubernetes, escrita, serie]
updated: 2026-12-12
status: ativo
---

# Série de blog: manifest.tf

## Objetivo

Transformar o **manifest.tf** (https://github.com/lukerops/manifest.tf) numa **série de
posts técnicos** no `daltonmatos.com` — agora que o blog voltou a rodar (hugo-coder +
Hugo 0.154). Cada post fecha sozinho, mas em ordem a série conta a história do motor:

> **o problema → o desenho inspirado no Kubernetes → como HCL faz o trabalho →
> validação → versionamento → testes → o que aprendi**

## Contexto (2026-12-12)

- **O que é:** um **processador de manifestos YAML escrito inteiramente em Terraform**
  (HCL puro, sem provider). Dois tipos de manifesto:
  - **CustomResourceDefinition** — descreve a interface (`group`, `kind`, `versions[].specSchema`);
  - **manifesto de recurso** — `apiVersion`/`kind`/`metadata`/`spec`, validado contra a CRD.
  - Retorno agrupado para `for_each`:
    `resources[apiGroup][kind][metadata.name] = manifest`.
- **Estrutura real no repo** (verificada em 2026-12-12): entrada fina (`manifests.tf`,
  `resources.tf`, `outputs.tf`) e o pipeline em módulos —
  `CustomResourceDefinition/{v1alpha1,v1alpha2}` (com subpastas por tipo de schema:
  `array`, `object`, `reduced_array`, `reduced_object`, `root_object`, `version`),
  `manifestValidation`, `schemaValidation/<tipo>`,
  `schemaProcessor/<tipo>/v{0,1,2}/{processor,validator}`, `resourceValidation`,
  `groupResources/groupByKind`.
- **Testes:** `.github/workflows/pr.yml` roda `terraform test` numa matrix
  Terraform **1.6.6 / 1.7.5 / 1.8.5 / 1.9.2**.
- **Uso:** uma lista de YAMLs como única entrada (`fileset(path.module, "./manifests/*.{yml,yaml}")`).
  Exemplo real: `examples/gcp-user-manager`.
- **No README já existem duas seções fortes de post:** "Sobre" (o desenho) e
  "Boas Práticas" (o mapa por versão + `merge` para não recriar recursos).
- **Blog:** `~/src/daltonmatos.com`, Hugo (hugo-coder), posts em `content/posts/*.md`,
  permalink `/:year/:month/:slug/`, `publishDir: docs` (publicado commitando `docs/`).
  28 posts hoje. O build via Actions é o projeto `blog-build-github-actions`.
- **Público:** quem usa Terraform e quer uma interface declarativa para times; e quem se
  interessa pelo "HCL é uma linguagem, não só config".

## Arco proposto (8 posts — a validar)

Ordem **didática** (problema → mecanismo → prática), não cronológica. Cada post é um
pedaço da história e deve ser legível sozinho.

| # | Tema | Gancho / o que precisa mostrar |
|---|---|---|
| 1 | **O problema: um processador de YAML em Terraform** | Times pedindo recursos, `locals`/`for_each` copiados e divergindo, por que uma interface YAML com cara de Kubernetes. Fecha com o "olá mundo": CRD + recurso + `module` + `resources`. |
| 2 | **A CRD é o schema: a interface mora no YAML** | `apiVersion`/`kind`/`metadata`/`spec`, `group` + `versions[].specSchema`, por que o schema fica no manifesto e não no código. |
| 3 | **HCL como linguagem: ler, validar e agrupar** | `yamldecode` + `fileset`, o fluxo (manifestos → CRDs → schema → validação → índice por group/kind/name) e por que esse formato de retorno é bom de `for_each`. |
| 4 | **Recursão sem loop recursivo: um módulo por tipo** | `object`/`array`/`reduced_*`/`root_object`; como o schema desce a árvore chamando módulos; o processador por tipo **versionado** (`v0`/`v1`/`v2`). |
| 5 | **Validação com mensagens que ajudam** | validators por tipo, erros descritivos, o que dá pra checar em HCL e o que não dá. |
| 6 | **Versionar a interface sem recriar infra** | `v1alpha1` → `v1alpha2`, o "map por versão + `merge`" (seção "Boas Práticas" do README) e por que `for_each` num map unificado evita destroy/create. |
| 7 | **Testar um módulo que não cria nada** | `terraform test`, matrix 1.6–1.9, fixtures por tipo, como se testa processamento puro. |
| 8 | **O que aprendi (e o que faria diferente)** | Limites do HCL, custo de manter (arquivos por tipo × versão), quando **não** usar, próximos passos do projeto. |

Opcional: um post **receita de adoção** ("como plugar isso no seu repo em 15 min") ou um
apêndice no post 1, dependendo do tamanho.

## Tarefas

- [ ] validar o arco com o Dalton (cortar/juntar/mudar a ordem — 8 pode virar 6)
- [ ] decidir o **formato da série** no Hugo (ver decisões em aberto)
- [ ] escrever o post 1 (esqueleto → rascunho → revisão)
- [ ] cada post: `content/posts/<slug>.md`, preview com `hugo server -M`, revisão do
      Dalton e, só depois do OK, `hugo` + commit do `docs/` + push (p-09; **sem E2E**)
- [ ] **conferir o código antes de publicar cada trecho** (o repo é a fonte; citar versão/commit)
- [ ] cross-links entre os posts + link pro repo/README
- [ ] opcional: diagramas do fluxo (Mermaid se o tema renderizar, ou imagem)

## Decisões em aberto

1. **Taxonomia de série:** tag própria (`manifest-tf`) + página de série, ou só
   `series` nativa do Hugo com um `layouts/series/term.html`? O coder pode não ter
   template — checar antes.
2. **Ordem:** didática (a proposta acima) × cronológica (como o projeto evoluiu).
3. **Nível:** tutorial reproduzível × narrativa de engenharia (o "porquê" manda).
4. **Tamanho:** posts curtos (5–8 min) × longos (15+). Sugestão: curtos, com código no
   gist/repo.
5. **Idioma:** pt-BR no texto (padrão do blog); identificadores/comentários de código
   seguem o repo (inglês).
6. **Reciclagem:** README como base do post 2 e "Boas Práticas" como base do post 6 —
   reescrever, não colar.

## Próximo passo

1. Dalton revisa o arco (tabela acima): o que corta, o que junta, o que muda de ordem.
2. Fechar a decisão de taxonomia/formato da série no Hugo.
3. Escrever o **post 1** (título, ganchos, trechos reais do repo).

## Links

- Repo: https://github.com/lukerops/manifest.tf
- README (pt-BR, com "Boas Práticas"): https://github.com/lukerops/manifest.tf#readme
- Exemplo real: `examples/gcp-user-manager`
- CI: `.github/workflows/pr.yml` (`terraform test`, matrix 1.6–1.9)
- Blog: `~/src/daltonmatos.com` (Hugo + hugo-coder)
- Memória do blog: `plans/projeto/modernizar-blog-daltonmatos.md` e
  `plans/projeto/blog-build-github-actions.md`

## Notas

- **Não inventar código:** cada trecho publicado sai do repo real, com versão/commit citado.
- **Publicar post** hoje = `hugo` (regenera `docs/`) + commit + push no `master` (Pages
  legacy). Se o `blog-build-github-actions` entrar antes, o fluxo muda.
- O repo do blog é **clone flat** (p-05) e `docs/` é artefato gerado e commitado.
- O repo está sob **`lukerops`** (não `daltonmatos`) — citar como está.
- A série depende do blog estar de pé: está (hugo-coder, `ee471c6`/`9d6b183`).
