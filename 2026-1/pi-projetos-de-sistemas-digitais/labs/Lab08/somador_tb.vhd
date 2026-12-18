library IEEE;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; -- Biblioteca extra para usar números decimais no laço FOR

entity somador_tb is
end somador_tb;

architecture sim of somador_tb is
    signal SW_tb : std_logic_vector(3 downto 0);   -- Fios das 4 chaves virtuais
    signal LEDR_tb : std_logic_vector(2 downto 0); -- Fios dos 3 LEDs virtuais
begin
    -- Conecta o arquivo principal (Top-Level) na bancada de teste
    DUT: entity work.somador
        port map (SW => SW_tb, LEDR => LEDR_tb);

    process
    begin
        -- Laço para varrer todas as 16 combinações possíveis das chaves automaticamente
        for i in 0 to 3 loop      -- Varia o "Número B" (chaves 3 e 2) de 0 até 3
            for j in 0 to 3 loop  -- Varia o "Número A" (chaves 1 e 0) de 0 até 3
                
                -- Transforma os números (i e j) em binário e "junta" (concatena com &) nos 4 fios do SW_tb
                SW_tb <= std_logic_vector(to_unsigned(i, 2)) & std_logic_vector(to_unsigned(j, 2));
                
                wait for 10 ns; -- Espera 10 ns para o gráfico dar o pulinho visual
            end loop;
        end loop;
        wait;
    end process;
end sim;