# Projeto 1 — ULA (Unidade Lógica e Aritmética)

ULA modular em VHDL: cada bloco é uma entidade separada, reunida num `package` e selecionada pela ULA principal, com saída no display de 7 segmentos.

| Bloco | Arquivo | Testbench |
|---|---|---|
| Meio somador / somador completo | [meio_somador.vhd](meio_somador.vhd) · [somador_completo.vhd](somador_completo.vhd) | — |
| Somador de 4 bits | [somador_4bits.vhd](somador_4bits.vhd) | [tb](testbenches/somador_4bits_tb.vhd) · [print](prints/somador_4bits_tb.png) |
| Multiplicador de 2 bits | [multiplicador_2bits.vhd](multiplicador_2bits.vhd) | [tb](testbenches/multiplicador_2bits_tb.vhd) · [print](prints/multiplicador_2bits_tb.png) |
| Comparador | [comparador.vhd](comparador.vhd) | [tb](testbenches/comparador_tb.vhd) · [print](prints/comparador_tb.png) |
| Decodificador de 7 segmentos | [decodificador_7seg.vhd](decodificador_7seg.vhd) | — |
| ULA principal + pacote | [ula_principal.vhd](ula_principal.vhd) · [pacote_ula.vhd](pacote_ula.vhd) | [tb](testbenches/ula_principal_tb.vhd) · [print](prints/ula_tb.png) |

## Integrantes

- Rafael Malagueta Ricci
- Ricardo Sanches
