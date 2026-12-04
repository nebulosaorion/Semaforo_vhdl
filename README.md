# Controlador de semáforos em VHDL

Trabalho da disciplina de Sistemas Digitais: controle de três semáforos por uma máquina de estados, com botão de pedestre.

**Autores:** Lucas Silvestre (155525) e Miriã Evangelista (166627)

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| [`semaforo_vhdl/semaforo.vhd`](semaforo_vhdl/semaforo.vhd) | Descrição do circuito |
| [`semaforo_vhdl/semaforo_boolean.xdc`](semaforo_vhdl/semaforo_boolean.xdc) | Pinagem e restrição de clock para a placa Boolean |

## Entradas e saídas

| Sinal | Direção | Função | Pino(s) |
|---|---|---|---|
| `relogio` | entrada | Clock de 100 MHz | F14 |
| `reiniciar` | entrada | Reset assíncrono (BTN0) | J2 |
| `botao_pedestre` | entrada | Pedido de parada (BTN1) | J5 |
| `D_Almeida(2..0)` | saída | Semáforo 1 | R5, T5, T6 |
| `P_Vargas_ida(2..0)` | saída | Semáforo 2 | P6, R6, R7 |
| `P_Vargas_volta(2..0)` | saída | Semáforo 3 | R4, P5, T4 |

Os pinos das saídas estão listados do bit 2 ao bit 0 e acionam LEDs externos na protoboard.

Cada semáforo usa um bit por cor:

| Valor | Cor |
|---|---|
| `100` | Verde |
| `010` | Amarelo |
| `001` | Vermelho |

## Lógica do circuito

O projeto é dividido em quatro processos.

### 1. Divisor de frequência

Conta os ciclos do clock de 100 MHz e inverte `clk_1hz` a cada meio segundo, gerando um sinal de 1 Hz. A constante `CICLOS_1S` é um `generic`, então pode ser reduzida para acelerar a simulação.

### 2. Botão de pedestre

- O botão passa por dois flip-flops em série (`botao_1` e `botao_2`) para ser sincronizado com o clock.
- Quando o botão é detectado, o sinal `parada` é ativado.
- `parada` só é liberado, com o botão já solto, logo depois de uma borda de subida de `clk_1hz`.
- A ativação é evitada no mesmo instante em que `clk_1hz` sobe.

Assim, mesmo um toque curto mantém a parada até a máquina de estados registrá-la.

### 3. Máquina de estados (parte síncrona)

A cada borda de subida de `clk_1hz`, o estado atual recebe o próximo estado. O `reiniciar` leva a máquina para `SEGURANCA`.

### 4. Máquina de estados (parte combinacional)

Define as luzes e o próximo estado. Cada estado dura **1 segundo**.

| Estado | D_Almeida | P_Vargas_ida | P_Vargas_volta | Próximo estado |
|---|---|---|---|---|
| `SEGURANCA` | Vermelho | Vermelho | Vermelho | `VERDE_ALMEIDA` |
| `VERDE_ALMEIDA` | **Verde** | Vermelho | Vermelho | `AMARELO_ALMEIDA` |
| `AMARELO_ALMEIDA` | **Amarelo** | Vermelho | Vermelho | `VERMELHO_1` |
| `VERMELHO_1` | Vermelho | Vermelho | Vermelho | `VERDE_IDA` |
| `VERDE_IDA` | Vermelho | **Verde** | Vermelho | `AMARELO_IDA` |
| `AMARELO_IDA` | Vermelho | **Amarelo** | Vermelho | `VERMELHO_2` |
| `VERMELHO_2` | Vermelho | Vermelho | Vermelho | `VERDE_VOLTA` |
| `VERDE_VOLTA` | Vermelho | Vermelho | **Verde** | `AMARELO_VOLTA` |
| `AMARELO_VOLTA` | Vermelho | Vermelho | **Amarelo** | `VERMELHO_3` |
| `VERMELHO_3` | Vermelho | Vermelho | Vermelho | `VERDE_ALMEIDA` |

`SEGURANCA` só ocorre ao ligar ou reiniciar. Depois disso, o ciclo se repete a cada 9 segundos.

```mermaid
stateDiagram-v2
    [*] --> SEGURANCA
    SEGURANCA --> VERDE_ALMEIDA
    VERDE_ALMEIDA --> AMARELO_ALMEIDA
    AMARELO_ALMEIDA --> VERMELHO_1
    VERMELHO_1 --> VERDE_IDA
    VERDE_IDA --> AMARELO_IDA
    AMARELO_IDA --> VERMELHO_2
    VERMELHO_2 --> VERDE_VOLTA
    VERDE_VOLTA --> AMARELO_VOLTA
    AMARELO_VOLTA --> VERMELHO_3
    VERMELHO_3 --> VERDE_ALMEIDA
```

### Parada de pedestre

Enquanto `parada` está ativo, os três semáforos ficam vermelhos e a máquina **permanece no mesmo estado** (essas transições foram omitidas no diagrama). Ao ser liberada, as luzes daquele estado voltam e o ciclo continua de onde parou.

## Como executar

1. Crie um projeto no Vivado para a placa Boolean.
2. Adicione `semaforo.vhd` como fonte e `semaforo_boolean.xdc` como arquivo de restrições.
3. Execute a síntese, a implementação e gere o bitstream.
4. Grave a placa pelo Hardware Manager.
