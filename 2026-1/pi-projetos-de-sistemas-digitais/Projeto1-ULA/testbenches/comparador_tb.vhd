library IEEE;
use ieee.std_logic_1164.all;

entity comparador_tb is
end comparador_tb;

architecture sim of comparador_tb is
    -- Fios virtuais
    signal a_tb, b_tb             : std_logic_vector(3 downto 0);
    signal equ_tb, grt_tb, lst_tb : std_logic;
begin
    -- Instanciando a peça que será testada
    DUT: entity work.comparador
        port map (
            a => a_tb, 
            b => b_tb, 
            equ => equ_tb, 
            grt => grt_tb, 
            lst => lst_tb
        );

    -- Rotina de testes, somente 1 deles podem ser verdadeiros (o resto é 0, mas e testado 1 de cada vez)
    process
    begin
        -- Teste 1: A = B (5 e 5). Esperado: equ_tb = '1'
        a_tb <= "0101"; b_tb <= "0101"; 
        wait for 20 ns; 
        
        -- Teste 2: A > B (8 e 7). Esperado: grt_tb = '1'
        a_tb <= "1000"; b_tb <= "0111"; 
        wait for 20 ns; 
        
        -- Teste 3: A < B (2 e 12). Esperado: lst_tb = '1'
        a_tb <= "0010"; b_tb <= "1100"; 
        wait for 20 ns; 
        
        -- Teste 4: Casos extremos (15 e 0). Esperado: grt_tb = '1'
        a_tb <= "1111"; b_tb <= "0000"; 
        wait for 20 ns;

        wait; -- Fim da simulação
    end process;
end sim;