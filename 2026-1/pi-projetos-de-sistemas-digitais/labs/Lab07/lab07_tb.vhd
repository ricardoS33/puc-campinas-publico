library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; -- Necessário para a conversão to_unsigned

entity lab07_tb is
-- Testbench não possui portas (entity vazia)
end lab07_tb;

architecture tb of lab07_tb is

    -- 1. Declaração do Componente que vamos testar (UUT - Unit Under Test)
    component lab07
        port(
            SW   : in std_logic_vector(2 downto 0);
            hex7 : out std_logic_vector(0 to 6);
            hex5 : out std_logic_vector(0 to 6);
            hex3 : out std_logic_vector(0 to 6);
            hex1 : out std_logic_vector(0 to 6)
        );
    end component;

    -- 2. Sinais internos para conectar ao componente
    signal s_SW   : std_logic_vector(2 downto 0);
    signal s_hex7 : std_logic_vector(0 to 6);
    signal s_hex5 : std_logic_vector(0 to 6);
    signal s_hex3 : std_logic_vector(0 to 6);
    signal s_hex1 : std_logic_vector(0 to 6);

begin

    -- 3. Instanciação da Unidade Sob Teste (UUT)
    instancia_lab07: lab07 port map (
        SW   => s_SW,
        hex7 => s_hex7,
        hex5 => s_hex5,
        hex3 => s_hex3,
        hex1 => s_hex1
    );

    -- 4. Processo de Estímulo com o Loop sugerido
    process
    begin
        -- O loop percorre de 0 até 7 (todas as combinações de 3 bits)
        for i in 0 to 7 loop
            -- Convertemos o inteiro 'i' para um vetor de 3 bits
            s_SW <= std_logic_vector(to_unsigned(i, 3));
            
            -- Esperamos um tempo para a simulação processar a mudança
            wait for 100 ns; 
        end loop;

        -- O 'wait' sozinho faz o processo parar aqui, 
        -- impedindo que ele reinicie o loop infinitamente.
        wait;
    end process;

end tb;