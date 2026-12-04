# p-10. Instalações — nunca sem OK

- **NUNCA** instalar pacote/binário — global ou local — sem **avisar antes, explicar
  por quê e pedir o OK explícito**. Vale para `npm i -g`, `pip install`, `go install`,
  `apt`/`brew`, `corepack`, `asdf install`, `curl | sh` etc.
- Vale também para "atalhos" que criam algo fora do repo (um shim/wrapper no PATH, um
  binário global): se cria ferramenta nova na máquina, é instalação — pare e peça o OK.
- Ao propor, diga: **o que falta**, **por que é necessário**, **o comando exato** e o
  impacto (global? no repo? precisa sudo?).
- **Preferir o que já existe**: o binário do próprio repo (ex.: `.yarn/releases/yarn-*.cjs`),
  o que já está no asdf, o que está em `node_modules/.bin`. Sem instalar nada.
- Não instalar para "resolver" um erro antes de entender a causa — o erro pode ser de
  configuração/ambiente (ex.: `NODE_EXTRA_CA_CERTS` para TLS corporativo), não de
  ferramenta ausente.
