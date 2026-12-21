# monitor-input-switch

Troca a entrada HDMI do monitor LG automaticamente quando o mouse Bluetooth
(Logitech MX Master 3S) reconecta em uma das máquinas — o teclado Anne Pro 2 não
dispara (ver "Gatilho único" abaixo).

## Como funciona

- Cada máquina tem uma config em **`~/.config/monitor-input-switch.conf`**
  (arquivo do próprio usuário, editável sem sudo) com o código da sua entrada no
  monitor:
  - máquina ligada na **HDMI-1** → `INPUT_CODE=0x0090`
  - máquina ligada na **HDMI-2** → `INPUT_CODE=0x0091`
- O barramento I2C (`/dev/i2c-N`) **não é fixo**: o script descobre qual conector
  HDMI (`/sys/class/drm/card*-HDMI-A-*`) está ligado ao monitor pelo EDID
  (procurando o nome do monitor) e resolve o `/dev/i2c-N` pelo link `ddc`.
- Regra udev (`99-monitor-input-switch.rules.in`, instalada em
  `/etc/udev/rules.d/99-monitor-input-switch.rules` já com o caminho da config):
  quando o mouse MX Master 3S aparece como device de input Bluetooth
  (`ACTION=="add"`), o script roda e "rouba" a entrada ativa do monitor — o
  laptop que acabou de receber a conexão manda `setvcp xF4 <código>` pelo canal
  lateral LG (endereço de origem `0x50`, porque o `VCP 60` padrão é ignorado
  por esse firmware; o comando só pisca e não troca).
- **Gatilho único (padrão: só o mouse):** teclado e mouse não podem disparar os
  dois, senão o script roda de novo quando o segundo dispositivo reconecta e a
  tela pisca à toa. O padrão é o mouse porque é o primeiro a ser conectado no
  dia a dia (para acordar/ativar a saída HDMI da outra máquina); o teclado vem
  depois e não dispara. O dispositivo é **parametrizável** no `install.sh`:
  `--trigger-id VENDOR:PRODUCT` (ou `--trigger-vendor`/`--trigger-product`) e
  `--trigger-reason nome` (rótulo no log) — ver "Escolhendo o dispositivo de
  gatilho". Não dá para detectar "já estou na entrada X" pelo DDC/CI nesse LG
  (o `getvcp 60` é inválido e o `getvcp xF4` devolve um valor constante,
  `0x001e`), por isso a solução é gatilho único.
- Debounce de 3s fica como segurança extra (ex.: reentrega/eventos repetidos do
  udev); lock em `/run/monitor-input-switch.lock` serializa execuções
  concorrentes.
- Log em `/var/log/monitor-input-switch.log`.

## Códigos e protocolo: MCCS padrão × canal lateral LG

Os códigos `0x0090` / `0x0091` que ficam no `INPUT_CODE` **não são universais**:
são valores do **canal lateral proprietário da LG** (VCP `xF4`, endereço de origem
`0x50`), usados porque o `VCP 0x60` padrão não funciona nesses monitores. Vale
separar as duas camadas:

### 1. Padrão MCCS (o que a maioria dos monitores deveria usar)

- Feature **`0x60` (Input Source)**, com valores padronizados do tipo:
  `0x0F` = DisplayPort-1, `0x11` = HDMI-1, `0x12` = HDMI-2, `0x1B` = USB-C.
- Num monitor que implementa direito, dá para **descobrir** o que ele suporta:
  [`ddcutil capabilities`](https://www.ddcutil.com/) mostra
  `Feature: 60 (Input Source)` com os valores e nomes; `ddcutil setvcp 60 0x12`
  troca a entrada de verdade.
- Cada modelo pode variar nos valores, mas é consultável e segue o padrão — é o
  caminho para monitores de outras marcas.

### 2. Canal lateral LG (o que este script usa)

- Vários LG ultrawide recentes **quebram o `VCP 0x60`**: `getvcp 60` devolve
  valor inválido (`sl=0x00`, `cur_val=0`) e `setvcp 60` só faz a tela piscar e
  voltar — o firmware ignora a escrita.
- A LG expõe então um canal lateral não-padrão: **endereço de origem `0x50`**,
  VCP **`0xF4`** (`monitor-input-switch:30-31`, `132-160`). Os valores são
  definidos pelo **firmware LG**:
  - `0x0090` = HDMI-1
  - `0x0091` = HDMI-2
  - `0xD0` = DP, `0xD1` = USB-C (em muitos; há variações por modelo — ex.:
    29UM69G usa `0xC0`/`0xE0`)
- Esses valores **não são consultáveis pelo DDC/CI**: no `capabilities` o `F4`
  aparece só como `Manufacturer specific feature`, sem valores nem semântica.
  Foram descobertos por engenharia reversa e estão tabelados no
  [wiki do ddcutil](https://github.com/rockowitz/ddcutil/wiki/Switching-input-source-on-LG-monitors)
  (que lista os modelos confirmados e os que não aceitam — alguns LG, como o
  38GN950-B, reconhecem o comando mas o firmware reverte). Discussões e relatos
  no GitHub do ddcutil:
  - [issue #100 — LG 29UM69G fails switching input](https://github.com/rockowitz/ddcutil/issues/100)
    (o caso clássico: `getvcp 60` devolve `0` e `setvcp 60` só pisca);
  - [issue #404 — Can't switch monitor input](https://github.com/rockowitz/ddcutil/issues/404)
    (aponta o canal lateral `xF4`/`0x50` e tem mais relatos de modelos LG);
  - [issue #283 — LG 34GK950-F Input switch](https://github.com/rockowitz/ddcutil/issues/283)
    (discussão sobre as limitações do `VCP 60` em LG).
- Como cada pessoa descobre os seus: se for LG da mesma família, conferir a
  tabela do wiki pelo modelo ou testar os candidatos conhecidos com o monitor à
  vista (`0x90`/`0x91` HDMI, `0xD0`/`0xD1` DP/USB-C). Se for outra marca (ou um
  LG que aceite o `VCP 60` padrão), este script **não cobre ainda**: ele sempre
  manda `xF4`/`0x50` (LG-specific); seria preciso um modo `VCP 60`/origem `0x51`.

Ou seja: o `INPUT_CODE` por máquina não é uma calibração do monitor em si — é
**qual valor do protocolo LG corresponde à porta HDMI onde aquela máquina está
plugada** (`0x0090` na HDMI-1, `0x0091` na HDMI-2).

## Máquina nova — passo a passo (do zero até funcionar)

**Pré-requisitos:** Linux com systemd/udev, Python 3 (já vem no Ubuntu), teclado
Anne Pro 2 e mouse MX Master 3S **pareados via Bluetooth** nesta máquina, e o
monitor LG ligado a uma das entradas HDMI. O `ddcutil` **não** é necessário
(runtime só precisa de Python 3).

1. **Ter o código na máquina.** O projeto vive em
   `~/.dotfiles/desktop/monitor-input-switch/`. Numa máquina nova, clone/atualize
   o dotfiles (se o projeto ainda não estiver commitado/pushado, copie a pasta à
   mão — ex.: `scp -r`).
2. **Ver em qual entrada HDMI do monitor esta máquina está ligada:**
   HDMI-1 → `0x0090`; HDMI-2 → `0x0091`. (É o único dado que muda por máquina.)
3. **Conferir o pareamento Bluetooth** (uma vez):
   ```bash
   bluetoothctl devices
   ```
   Deve listar `AnnePro2` e `MX Master 3S` pareados. Se faltar, pareie antes.
4. **Validar a descoberta do monitor/barramento, sem instalar nada ainda:**
   ```bash
   cd ~/.dotfiles/desktop/monitor-input-switch
   ./monitor-input-switch --input-code 0x0091 --dry-run --force --verbose
   ```
   Esperado (troque `0x0091` pelo código da sua entrada):
   ```text
   DRY-RUN reason=manual input=0x0091 config=... connector=card1-HDMI-A-1 bus=/dev/i2c-3 packet=50 84 03 f4 00 91 dc
   ```
   (Antes do `install.sh`, se `~/.config/monitor-input-switch.conf` ainda não
   existe, o `config=` aparece como `/etc/monitor-input-switch.conf` — é só o
   fallback; o `--input-code` da linha de comando prevalece.)
   Se `connector`/`bus` vierem corretos, a autodetecção achou o monitor pelo
   EDID. Se o monitor tiver outro nome, passe `--monitor-name "NOME"` ou ajuste
   depois no `.conf` (`MONITOR_NAME`).
5. **Instalar (sudo só nesta etapa):**
   ```bash
   sudo ./install.sh --input-code 0x0091
   ```
   Isso instala o script em `/usr/local/sbin`, gera
   `/etc/udev/rules.d/99-monitor-input-switch.rules` apontando para a sua config,
   cria **`~/.config/monitor-input-switch.conf`** (dono = seu usuário) se não
   existir e roda `udevadm control --reload-rules`. Não precisa reboot.
6. **Conferir o que foi instalado:**
   ```bash
   cat ~/.config/monitor-input-switch.conf
   grep -- '--config' /etc/udev/rules.d/99-monitor-input-switch.rules
   sudo /usr/local/sbin/monitor-input-switch --dry-run --force --verbose
   ```
   O `grep` deve mostrar o caminho `/home/SEU_USUARIO/.config/monitor-input-switch.conf`
   dentro das duas linhas `RUN+=`.
7. **Teste real da escrita (opcional; a tela troca de fato):**
   ```bash
   sudo /usr/local/sbin/monitor-input-switch --force --verbose
   ```
   Manda o comando para a entrada configurada. Com a outra máquina com sinal
   ativo, o monitor deve trocar para esta máquina.
8. **Teste do gatilho automático (o teste que vale):**
   ```bash
   sudo tail -f /var/log/monitor-input-switch.log
   ```
   Com o log aberto, troque o perfil do mouse (o gatilho padrão; se tiver
   configurado outro dispositivo, o dele) para esta máquina. Deve aparecer
   algo como
   `OK reason=mx-master-3s input=0x0091 config=... bus=/dev/i2c-3 ...` e o
   monitor deve trocar para a entrada configurada. Conectar o teclado depois
   não dispara nada (gatilho único, sem piscada).
   Se não trocar, o log diz se o script nem rodou (regra/udev) ou se rodou e
   falhou (barramento/escrita).
9. **Repetir nas outras máquinas** com o `INPUT_CODE` da entrada delas
   (`0x0090` na HDMI-1, `0x0091` na HDMI-2). Cada máquina só precisa da sua
   config; a que recebe a conexão Bluetooth é que "rouba" a entrada.

## Onde mora cada arquivo (e por quê)

| Arquivo | Lugar | Dono | Editável pelo usuário? |
| --- | --- | --- | --- |
| Config (`INPUT_CODE`, `MONITOR_NAME`, debounce) | `~/.config/monitor-input-switch.conf` | usuário | **sim** |
| Fonte do script / regra / instalador | `~/.dotfiles/desktop/monitor-input-switch/` | usuário | **sim** |
| Script em execução | `/usr/local/sbin/monitor-input-switch` | root | não (o udev o executa como root) |
| Regra udev aplicada | `/etc/udev/rules.d/99-monitor-input-switch.rules` | root | não (udev só lê `/etc`, `/run`, `/usr/lib`) |

A regra udev **não** pode morar no home: o `systemd-udevd` só carrega regras de
`/etc/udev/rules.d`, `/run/udev/rules.d` e `/usr/lib/udev/rules.d` (todos root).
A fonte fica no dotfiles (editável); para aplicar uma mudança na regra:
`sudo ./install.sh --input-code 0x00XX` de novo (ou copiar e
`sudo udevadm control --reload-rules`). A config, essa sim, é lida a cada
execução e pode ser editada direto no home, sem sudo e sem reload.

## Instalação (em cada máquina)

```bash
# na máquina que está na HDMI-1:
sudo ./install.sh --input-code 0x0090

# na máquina que está na HDMI-2:
sudo ./install.sh --input-code 0x0091
```

O `install.sh` instala:
- `/usr/local/sbin/monitor-input-switch`
- `/etc/udev/rules.d/99-monitor-input-switch.rules` (apontando para a config do usuário)
- cria `~/.config/monitor-input-switch.conf` do dono do `sudo`, se ainda não existir

## Escolhendo o dispositivo de gatilho (vendor/product)

Por padrão o gatilho é o **MX Master 3S** (`046d:b034`). Para usar outro
dispositivo Bluetooth (teclado, outro mouse etc.), descubra o vendor e product
dele pelo jeito mais simples — o `Modalias` do BlueZ:

```bash
bluetoothctl devices                 # pega o MAC do device pelo nome
bluetoothctl info <MAC> | grep Modalias
```

O `Modalias` tem o formato `barramento:vXXXXpYYYYdZZZZ`; os 4 dígitos depois do
`v` são o vendor e os 4 depois do `p` são o product (o `dZZZZ` é a versão do
device, ignore). Exemplos reais desta máquina:

```text
Modalias: usb:v046DpB034d0009        -> vendor 046d, product b034  (MX Master 3S)
Modalias: bluetooth:v000DpF0E0d0110  -> vendor 000d, product f0e0  (Anne Pro 2)
```

Ou seja, `046d`/`b034` é só o mesmo par `vendor:product` que o `lsusb` mostraria
para um device USB (`Bus ... ID 046d:b034 ...`) — no Bluetooth o `lsusb` não
lista o aparelho em si, por isso o `bluetoothctl` é o caminho curto.

Alternativa (serve para qualquer device de input, USB ou Bluetooth):

```bash
# descobre qual /dev/input/eventN é o device (veja o nome):
grep -H . /sys/class/input/event*/device/name

# para o eventN escolhido, leia vendor e product (4 dígitos hex):
E=/sys/class/input/event16/device   # troque 16 pelo eventN do seu device
cat "$E/id/vendor" "$E/id/product"
# exemplo: 046d b034
```

(equivalente: `udevadm info -a -n /dev/input/eventN | grep -E 'ATTRS\{id/(vendor|product)\}'`)

Para um device **USB** direto, `lsusb` também mostra `ID vendor:product`; mas
cuidado com mouse/teclado via receptor USB (ex.: Logitech Bolt/Unifying): o
`lsusb` mostra o **receptor**, não o aparelho — e trocar o perfil do mouse não
gera um `add` de input no receptor. Nesse caso o gatilho udev teria que ser
outro (ou usar o Bluetooth).

E instale passando o ID:

```bash
sudo ./install.sh --input-code 0x0090 --trigger-id 046d:b034
# ou separado: --trigger-vendor 046d --trigger-product b034
# opcional: --trigger-reason meu-mouse   (vai pro log; padrão "mx-master-3s" para o mouse, "trigger" para outros)
```

A regra udev gerada casa só UMA combinação `id/vendor` + `id/product` — gatilho
único de propósito. Ela também exige `ENV{ID_BUS}=="bluetooth"`; se o seu
dispositivo for USB, remova essa condição no template
(`99-monitor-input-switch.rules.in`) antes de rodar o `install.sh`. Depois de
trocar o gatilho, repita o teste: o log deve mostrar o `reason` novo e não pode
aparecer mais o do dispositivo antigo.

## Testes

```bash
# mostra o que faria (config lida, barramento descoberto, pacote), sem enviar:
sudo /usr/local/sbin/monitor-input-switch --dry-run --force --verbose

# envia de verdade para a entrada configurada:
sudo /usr/local/sbin/monitor-input-switch --force --verbose

# forçar outro código/barramento pontualmente:
sudo /usr/local/sbin/monitor-input-switch --input-code 0x0091 --force --verbose
```

Rodando direto como usuário (sem sudo) o script também acha
`~/.config/monitor-input-switch.conf`, mas precisa de acesso ao `/dev/i2c-N`.

Para testar o gatilho real: troque o perfil do mouse (o gatilho configurado)
para a outra máquina e veja no log
(`sudo tail -f /var/log/monitor-input-switch.log`) se o evento chegou e se o
monitor trocou. O teclado pode ser trocado depois — não dispara nada.

## Dependências

Só Python 3 da biblioteca padrão (o `ddcutil` **não** é necessário para a troca:
o pacote do Ubuntu 24.04 é antigo demais e não tem `--i2c-source-addr`; o script
monta e escreve o pacote DDC/CI direto no `/dev/i2c-N`).
