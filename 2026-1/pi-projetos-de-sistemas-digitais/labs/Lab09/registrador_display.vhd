library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity registrador_display is
    Port (
        -- CLOCK_50 assumirá o papel do nosso clock em 50MGHz
        CLOCK_50  : in  STD_LOGIC ;                      
        -- SW(4) é o Enable, SW(3 downto 0) são os dados D
        SW   : in  STD_LOGIC_VECTOR (4 downto 0);  
        -- Saída para o display HEX1
        HEX1 : out STD_LOGIC_VECTOR (6 downto 0)   
    );
end registrador_display;

architecture Behavioral of registrador_display is
    -- Sinal intermediário que representa a saída Q do Flip-Flop (guarda o valor)
    signal q_reg : STD_LOGIC_VECTOR(3 downto 0) := "0000";
begin

    -- BLOCO 1: LÓGICA SEQUENCIAL (O Registrador de 4 bits)
    -- Sensível apenas ao clock. O sinal só é atualizado na borda de subida.
    process(CLOCK_50)
    begin
        if rising_edge(CLOCK_50) then
            if SW(4) = '1' then
                -- Atribuição do vetor de 4 bits de uma só vez
                q_reg <= SW(3 downto 0); 
            end if;
        end if;
    end process;


    -- BLOCO 2: LÓGICA COMBINACIONAL (em hexa)
    -- Sensível à mudança no valor armazenado (q_reg).
    -- Cobre TODAS as possibilidades com 'when others' para evitar problemas.
    process(q_reg)
    begin 
        -- onde '0' acende o segmento e '1' apaga.
        case q_reg is
            when "0000" => HEX1 <= "1000000"; -- 0
            when "0001" => HEX1 <= "1111001"; -- 1
            when "0010" => HEX1 <= "0100100"; -- 2
            when "0011" => HEX1 <= "0110000"; -- 3
            when "0100" => HEX1 <= "0011001"; -- 4
            when "0101" => HEX1 <= "0010010"; -- 5
            when "0110" => HEX1 <= "0000010"; -- 6
            when "0111" => HEX1 <= "1111000"; -- 7
            when "1000" => HEX1 <= "0000000"; -- 8
            when "1001" => HEX1 <= "0010000"; -- 9
            when "1010" => HEX1 <= "0001000"; -- A
            when "1011" => HEX1 <= "0000011"; -- b
            when "1100" => HEX1 <= "1000110"; -- C
            when "1101" => HEX1 <= "0100001"; -- d
            when "1110" => HEX1 <= "0000110"; -- E
            when "1111" => HEX1 <= "0001110"; -- F
            when others => HEX1 <= "1111111"; -- Tudo apagado por segurança
        end case;
    end process;

end Behavioral;