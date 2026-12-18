library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity lab06_tb is
end lab06_tb;

architecture sim of lab06_tb is
    -- Sinais de estímulo (devem ter o mesmo range da entidade)
    signal SW   : STD_LOGIC_VECTOR(3 downto 0); -- := "0000"; 
    signal LEDR : STD_LOGIC_VECTOR(0 downto 0);
    signal LEDG : STD_LOGIC_VECTOR(7 downto 7);

begin
    -- Instanciação
    uut: entity work.lab06
        port map (
            SW   => SW,
            LEDR => LEDR,
            LEDG => LEDG
        );

    stim_proc: process
    begin
        report "Iniciando teste das 16 combinacoes...";

        for i in 0 to 15 loop
            -- Converte o contador para vetor de 4 bits
            SW <= std_logic_vector(to_unsigned(i, 4));
            wait for 20 ns;
            
            -- Opcional: Mostrar no console os valores durante a simulação
            -- report "SW=" & integer'image(i) & " LEDR0=" & std_logic'image(LEDR(0));
        end loop;

        report "Teste finalizado!";
        wait; 
    end process;
end sim;