---
name: blogpost-troca-automatica-entrada-hdmi
description: Ideia de post contando a troca automática da entrada HDMI do monitor ao trocar de perfil teclado/mouse (CEC × DDC/CI, MCCS × canal lateral LG).
type: idea
cards: []
repos: [dotfiles]
tags: [blog, blogpost, hdmi, ddc-ci, mccs, lg, monitor, automacao, teclado, mouse, dotfiles]
updated: 2026-12-20
---

# Post: troca automática da entrada HDMI do monitor (a história do monitor-input-switch)

## O que é

Um post para o blog pessoal contando o projeto `monitor-input-switch`
(`~/.dotfiles/desktop/monitor-input-switch/`), que troca sozinho a entrada HDMI
do monitor LG quando o mouse Bluetooth (MX Master 3S) reconecta em um dos
laptops — gatilho único de propósito; o teclado Anne Pro 2 não dispara.

O fio do post, na ordem desejada:

1. **O porquê (a dor do dia a dia):** dois laptops ligados ao mesmo monitor LG
   (um em cada HDMI); trocar de máquina hoje exige trocar o perfil do teclado e
   do mouse **e** ir no menu/joystick do monitor escolher a porta HDMI. O
   incômodo é pequeno mas repetido todo dia — a automação tira esse passo
   manual (o laptop que recebe a conexão Bluetooth "rouba" a entrada ativa).
2. **A teoria por trás de como a troca funciona:**
   - O que o DDC/CI faz no cabo HDMI (canal I²C de controle, separado de
     áudio/vídeo; EDID, MCCS, VCP codes).
   - O comando padrão de seleção de entrada: VCP `0x60` (Input Source) com
     valores como `0x11` = HDMI-1, `0x12` = HDMI-2, `0x0F` = DP-1.
   - Como CEC é outra coisa (controle remoto entre aparelhos, "Active Source"
     etc.) e por que não era o caminho aqui — o monitor não implementa CEC e o
     laptop não tem controlador CEC.
3. **O plot twist da LG:** o monitor LG ultrawide não implementa o `VCP 0x60`
   corretamente — `getvcp 60` devolve valor inválido, `setvcp 60` só pisca e
   volta. Aí entra o caminho alternativo descoberto pela comunidade: o canal
   lateral da LG (endereço de origem `0x50`, VCP `0xF4`), com valores próprios
   de firmware (`0x0090` = HDMI-1, `0x0091` = HDMI-2, `0xD0` = DP etc.), que
   não aparecem no `capabilities` e precisaram de engenharia reversa;
   mencionar que o `ddcutil` do Ubuntu 24.04 é antigo demais para
   `--i2c-source-addr` e por isso o script monta o pacote DDC/CI na mão.
4. **A automação em si:** regra udev escutando a reconexão Bluetooth do
   **mouse** (gatilho único — teclado+mouse disparando os dois faziam a tela
   piscar na segunda vez), config por máquina (`INPUT_CODE`), descoberta do
   `/dev/i2c-N` pelo EDID do monitor (não fixar barramento), debounce só como
   segurança extra; por que não dá para detectar "já estou na entrada X" (o
   `getvcp 60` é inválido e o `getvcp xF4` devolve valor constante `0x001e`);
   parametrização do gatilho por vendor/product (`--trigger-id`) e como
   descobrir via `bluetoothctl info <MAC> | grep Modalias`; e o que aprendeu no
   caminho (por que config `~/.config` vs `/etc`, por que a regra udev não pode
   morar no home, por que o script precisa ser root-owned).

## Fontes: README × o que falta complementar (anotação 2026-12-20)

**Quando for escrever o post de fato, usar como base técnica o README do
projeto (`desktop/monitor-input-switch/README.md`)** — ele já tem:
"Como funciona", "Códigos e protocolo: MCCS padrão × canal lateral LG" (com os
links do wiki do ddcutil e das issues `#100`, `#404`, `#283`), "Máquina nova —
passo a passo", "Onde mora cada arquivo (e por quê)", "Escolhendo o dispositivo
de gatilho (vendor/product)" e "Dependências". O README **não** precisa ser
inflado com o que é narrativa de post; o que falta fica anotado aqui:

1. **CEC × DDC/CI (o README nem menciona CEC):** o post deve abrir pela
   pergunta "dá para trocar a entrada via HDMI-CEC?" e explicar por que não —
   CEC é controle entre aparelhos (TV/console), a seleção de entrada via CEC é
   o source se anunciando como "Active Source", monitor de PC raramente
   implementa CEC e laptop não tem controlador CEC; então fomos para DDC/CI.
2. **DDC/CI por baixo (o README só diz que o script monta o pacote):** explicar
   o frame — escravo I²C `0x37`, o primeiro byte `0x6e` entra só no checksum e
   **não** é escrito no buffer (o driver põe o endereço no barramento),
   `0x50` é o endereço de origem alternativo do canal lateral LG, `0x84` =
   tamanho com bit de comando, `0x03` = Set VCP Feature, `0xF4` = VCP, valor
   (ex.: `00 90`), checksum XOR; que `setvcp` é write-only (não há ACK de que o
   monitor mudou de estado) e que `getvcp` não serve para verificar a troca.
3. **A história da investigação e dos bugs (o que dá vida ao post):**
   - leitura DDC/CI ok (brilho 38/100) mas `getvcp 60` inválido e
     `setvcp 60` só piscando;
   - leitura funcionando na entrada HDMI inativa;
   - descoberta do canal lateral `xF4`/`0x50` (wiki do ddcutil / issues);
   - bug do pacote com `0x6e` sobrando (script "OK" mas firmware ignorava; o
     `ddcutil` escreve `raw_bytes[1:]`);
   - bug do gatilho duplo teclado+mouse (segunda conexão piscava a tela de
     novo) → gatilho único no mouse;
   - impossibilidade de idempotência via leitura (`getvcp xF4` = `0x001e`
     constante).
4. **Motivação e "como era antes":** detalhar a rotina (dois laptops, trocar
   os perfis de teclado/mouse e ainda o menu/joystick do monitor no meio do dia
   a dia); o README só tem a frase de abertura.
5. **Evidências e resultado:** um log real de sucesso
   (`OK reason=mx-master-3s input=0x0090 ... packet=50 84 03 f4 00 90 dd`), o
   teste ida/volta HDMI-1 → HDMI-2 → HDMI-1 e, se der, um GIF/vídeo da troca.
6. **Versões/portabilidade para quem for reproduzir:** Ubuntu 24.04 tem
   `ddcutil` 1.4.1 (sem `--i2c-source-addr`, que entrou na 2.2.0); o script
   roda só com Python 3 da stdlib; regra udev assume Bluetooth
   (`ENV{ID_BUS}=="bluetooth"`) e o script cobre só o canal lateral LG (outras
   marcas precisariam de um modo `VCP 60`/origem `0x51`).

## Por que pode valer

- É um caso concreto e didático de "a especificação diz uma coisa, o firmware
  faz outra" — bom gancho para explicar protocolos (HDMI, DDC/CI, MCCS, VCP)
  sem ser um texto seco de spec.
- Tem um enredo de investigação real: hipótese do CEC → DDC/CI padrão →
  descoberta do bug da LG → canal lateral `xF4`/`0x50` → validação com o
  monitor piscando e voltando até o comando certo funcionar.
- O código e a documentação já existem no dotfiles
  (`desktop/monitor-input-switch/README.md`, com a seção "Códigos e protocolo:
  MCCS padrão × canal lateral LG"), então o material-fonte está a mão.

## Gatilho para retomar

Quando o sistema estiver **funcionando de verdade** nas duas máquinas há uns
dias (script instalado via `install.sh` em cada uma, troca automática
confirmada pelo log `/var/log/monitor-input-switch.log`, gatilho único no mouse
sem piscada extra). Aí escrever o post usando o README do projeto como base
técnica + estas notas de complemento, e, se der, incluir um vídeo/GIF da troca.
