library IEEE;
use ieee.std_logic_1164.all;

entity meio_somador_tb is
end meio_somador_tb; -- Testbench não tem portas de entrada ou saída

architecture sim of meio_somador_tb is
    -- Sinais virtuais para fingir que são eletricidade
    signal a_tb, b_tb, sum_tb, carry_tb : std_logic;
begin
    -- Instancia a peça que será testada (DUT = Device Under Test)
    DUT: entity work.meio_somador
        port map (a => a_tb, b => b_tb, sum => sum_tb, carry => carry_tb);

    -- Processo que aplica a energia elétrica nos pinos de entrada
    process
    begin
        a_tb <= '0'; b_tb <= '0'; wait for 10 ns; -- Testa 0+0 e espera 10 nanosegundos
        a_tb <= '0'; b_tb <= '1'; wait for 10 ns; -- Testa 0+1
        a_tb <= '1'; b_tb <= '0'; wait for 10 ns; -- Testa 1+0
        a_tb <= '1'; b_tb <= '1'; wait for 10 ns; -- Testa 1+1
        wait; -- Fim da simulação
    end process;
end sim;