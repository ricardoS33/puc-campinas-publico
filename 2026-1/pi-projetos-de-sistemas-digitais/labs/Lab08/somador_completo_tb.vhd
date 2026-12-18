library IEEE;
use ieee.std_logic_1164.all;

entity somador_completo_tb is
end somador_completo_tb;

architecture sim of somador_completo_tb is
    -- Sinais virtuais para testar os 3 pinos de entrada e 2 de saída
    signal a_tb, b_tb, cin_tb, sum_tb, cout_tb : std_logic;
begin
    -- Conecta a peça no simulador
    DUT: entity work.somador_completo
        port map (a => a_tb, b => b_tb, cin => cin_tb, sum => sum_tb, cout => cout_tb);

    -- Rotina de testes do gráfico
    process
    begin
        a_tb <= '0'; b_tb <= '0'; cin_tb <= '0'; wait for 10 ns; -- Testa tudo zero
        a_tb <= '1'; b_tb <= '0'; cin_tb <= '0'; wait for 10 ns; -- Testa apenas 1 ligado
        a_tb <= '0'; b_tb <= '1'; cin_tb <= '1'; wait for 10 ns; -- Testa 1 + 1 (deve dar 2)
        a_tb <= '1'; b_tb <= '1'; cin_tb <= '1'; wait for 10 ns; -- Testa 1 + 1 + 1 (deve dar 3)
        wait;
    end process;
end sim;