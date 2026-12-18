library IEEE;
use ieee.std_logic_1164.all;

entity ula_principal_tb is
end ula_principal_tb;

architecture sim of ula_principal_tb is
    -- Sinais que simulam a placa física
    signal SW_tb   : std_logic_vector(10 downto 0) := (others => '0');
    signal LEDR_tb : std_logic_vector(5 downto 0);
    signal HEX6_tb, HEX4_tb, HEX2_tb, HEX0_tb : std_logic_vector(6 downto 0);
begin
    -- Instanciando a ULA inteira
    DUT: entity work.ula_principal
        port map (
            SW   => SW_tb,
            LEDR => LEDR_tb,
            HEX6 => HEX6_tb,
            HEX4 => HEX4_tb,
            HEX2 => HEX2_tb,
            HEX0 => HEX0_tb
        );

    process
    begin
        -- INSTRUÇÕES DE TESTE 

        -- Teste 1: SOMA (AluOp = "100") -> A = 4, B = 3. Resultado esperado: 7
        SW_tb(10 downto 7) <= "0100"; -- Chaves do A
        SW_tb(6 downto 3)  <= "0011"; -- Chaves do B
        SW_tb(2 downto 0)  <= "100";  -- Código ADD
        wait for 20 ns;

        -- Teste 2: SUBTRAÇÃO (AluOp = "101") -> A = 6, B = 2. Resultado tem que ser: 4
        SW_tb(10 downto 7) <= "0110"; 
        SW_tb(6 downto 3)  <= "0010"; 
        SW_tb(2 downto 0)  <= "101";  -- Código SUB
        wait for 20 ns;

        -- Teste 3: MULTIPLICAÇÃO (AluOp = "110") -> A = 3 (xx11), B = 3 (xx11). Resultado tem que ser: 9
        SW_tb(10 downto 7) <= "0011"; 
        SW_tb(6 downto 3)  <= "0011"; 
        SW_tb(2 downto 0)  <= "110";  -- Código MUL
        wait for 20 ns;

        -- Teste 4: COMPARAÇÃO (AluOp = "111") -> A = 5, B = 5. Resultado tem que ser: LDR3 (Equ) aceso
        SW_tb(10 downto 7) <= "0101"; 
        SW_tb(6 downto 3)  <= "0101"; 
        SW_tb(2 downto 0)  <= "111";  -- Código COMP
        wait for 20 ns;

        -- Teste 5: LÓGICA AND (AluOp = "001") -> A = 1100, B = 1010. Resultado tem que ser: 1000
        SW_tb(10 downto 7) <= "1100"; 
        SW_tb(6 downto 3)  <= "1010"; 
        SW_tb(2 downto 0)  <= "001";  -- Código AND
        wait for 20 ns;

        wait; -- Fim da simulação
    end process;
end sim;