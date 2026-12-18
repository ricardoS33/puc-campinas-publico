library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lab10 is
    port (
        KEY  : in  std_logic_vector(3 downto 0); -- KEY(3): Clock, KEY(0): Reset Assíncrono
        SW   : in  std_logic_vector(0 downto 0); -- SW(0): Enable
        LEDR : out std_logic_vector(3 downto 0); -- LEDs vermelhos (saída binária)
        HEX0 : out std_logic_vector(6 downto 0)  -- Display 7 segmentos (saída Hexadecimal)
    );
end lab10;

architecture rtl of lab10 is
    -- Sinal interno para o contador de 4 bits
    signal count : unsigned(3 downto 0) := "0000";
begin

    -- Processo do Contador com Reset Assíncrono
    process(KEY(3), KEY(0))
    begin
        -- Reset assíncrono: se KEY(0) for pressionado 
        if KEY(0) = '0' then
            count <= "0000";
            
        -- Clock: conta quando o botão KEY(3) é pressionado 
        elsif rising_edge(KEY(3)) then
            -- Enable: só conta se a chave SW(0) estiver ativada
            if SW(0) = '1' then
                count <= count + 1;
            end if;
        end if;
    end process;

    -- Atribuição direta da contagem para os LEDs vermelhos
    LEDR(3 downto 0) <= std_logic_vector(count);

    -- Decodificador para o Display de 7 Segmentos 
    process(count)
    begin
        case count is
            when "0000" => HEX0 <= "1000000"; -- 0
            when "0001" => HEX0 <= "1111001"; -- 1
            when "0010" => HEX0 <= "0100100"; -- 2
            when "0011" => HEX0 <= "0110000"; -- 3
            when "0100" => HEX0 <= "0011001"; -- 4
            when "0101" => HEX0 <= "0010010"; -- 5
            when "0110" => HEX0 <= "0000010"; -- 6
            when "0111" => HEX0 <= "1111000"; -- 7
            when "1000" => HEX0 <= "0000000"; -- 8
            when "1001" => HEX0 <= "0010000"; -- 9
            when "1010" => HEX0 <= "0001000"; -- A
            when "1011" => HEX0 <= "0000011"; -- b
            when "1100" => HEX0 <= "1000110"; -- C
            when "1101" => HEX0 <= "0100001"; -- d
            when "1110" => HEX0 <= "0000110"; -- E
            when "1111" => HEX0 <= "0001110"; -- F
            when others => HEX0 <= "1111111"; -- Display apagado
        end case;
    end process;

end rtl;