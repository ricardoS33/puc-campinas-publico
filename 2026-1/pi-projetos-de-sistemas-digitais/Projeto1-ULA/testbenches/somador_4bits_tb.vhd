library IEEE;
use ieee.std_logic_1164.all;

entity somador_4bits_tb is
end somador_4bits_tb;

architecture sim of somador_4bits_tb is
    -- Fios virtuais para plugar na peça
    signal a_tb, b_tb : std_logic_vector(3 downto 0);
    signal cin_tb     : std_logic;
    signal sum_tb     : std_logic_vector(3 downto 0);
    signal cout_tb    : std_logic;
begin
    -- Instanciando a peça que será testada 
    DUT: entity work.somador_4bits
        port map (
            a => a_tb, b => b_tb, cin => cin_tb, sum => sum_tb, cout => cout_tb
        );

    -- Rotina de testes
    process
    begin
        -- Teste 1: 5 + 3 = 8 (Sem carry de entrada só para testar)
        a_tb <= "0101"; b_tb <= "0011"; cin_tb <= '0'; 
        wait for 20 ns;
        
        -- Teste 2: 15 + 1 = 16 (Deve gerar 0000 no sum e acender o Cout)
        a_tb <= "1111"; b_tb <= "0001"; cin_tb <= '0'; 
        wait for 20 ns;

        -- Teste 3: 7 + 2 + 1(cin) = 10
        a_tb <= "0111"; b_tb <= "0010"; cin_tb <= '1'; 
        wait for 20 ns;

        wait; -- para a simualação
    end process;
end sim;