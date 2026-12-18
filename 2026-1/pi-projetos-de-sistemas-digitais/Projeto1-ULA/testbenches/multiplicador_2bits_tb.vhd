library IEEE;
use ieee.std_logic_1164.all;

entity multiplicador_2bits_tb is
end multiplicador_2bits_tb;

architecture sim of multiplicador_2bits_tb is
    -- Fios virtuais para as entradas de 2 bits e saída de 4 bits
    signal a_tb, b_tb : std_logic_vector(1 downto 0);
    signal prod_tb    : std_logic_vector(3 downto 0);
begin
    -- Instanciando a sua peça
    DUT: entity work.multiplicador_2bits
        port map (
            a => a_tb, 
            b => b_tb, 
            prod => prod_tb
        );

    -- Rotina de testes
    process
    begin
        -- Teste 1: Zero
        a_tb <= "00"; b_tb <= "00"; 
        wait for 20 ns; 
        
        -- Teste 2: 1 * 2 = 2 (0010)
        a_tb <= "01"; b_tb <= "10"; 
        wait for 20 ns; 
        
        -- Teste 3: 3 * 2 = 6 (0110)
        a_tb <= "11"; b_tb <= "10"; 
        wait for 20 ns; 
        
        -- Teste 4: O valor máximo 3 * 3 = 9 (1001)
        a_tb <= "11"; b_tb <= "11"; 
        wait for 20 ns; 
        
        wait; -- Fim da simulação
    end process;
end sim;