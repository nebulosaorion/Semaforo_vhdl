## RELOGIO 100 MHz
set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports {relogio}]
create_clock -period 10.000 -name clk_100 [get_ports {relogio}]

## REINICIAR (botao BTN0)
set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVCMOS33} [get_ports {reiniciar}]

## BOTAO DO PEDESTRE (BTN1): todos vermelhos, depois continua de onde parou
set_property -dict {PACKAGE_PIN J5 IOSTANDARD LVCMOS33} [get_ports {botao_pedestre}]

## LEDs externos na protoboard: PMOD C (8 sinais) e um sinal no PMOD D, ambos no conector J2
## (bit 0=vermelho, bit 1=amarelo, bit 2=verde)

## SEMAFORO 1: D_Almeida
set_property -dict {PACKAGE_PIN T6 IOSTANDARD LVCMOS33} [get_ports {D_Almeida[0]}]
set_property -dict {PACKAGE_PIN T5 IOSTANDARD LVCMOS33} [get_ports {D_Almeida[1]}]
set_property -dict {PACKAGE_PIN R5 IOSTANDARD LVCMOS33} [get_ports {D_Almeida[2]}]

## SEMAFORO 2: P_Vargas_ida
set_property -dict {PACKAGE_PIN R7 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_ida[0]}]
set_property -dict {PACKAGE_PIN R6 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_ida[1]}]
set_property -dict {PACKAGE_PIN P6 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_ida[2]}]

## SEMAFORO 3: P_Vargas_volta
set_property -dict {PACKAGE_PIN T4 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_volta[0]}]
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_volta[1]}]
set_property -dict {PACKAGE_PIN R4 IOSTANDARD LVCMOS33} [get_ports {P_Vargas_volta[2]}]

## CONFIGURACAO DO BITSTREAM
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
