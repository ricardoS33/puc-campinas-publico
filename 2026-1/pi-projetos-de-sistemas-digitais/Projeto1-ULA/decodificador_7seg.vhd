library IEEE;
use ieee.std_logic_1164.all;

entity decodificador_7seg is
    port (
        bin : in std_logic_vector(3 downto 0); 
        seg : out std_logic_vector(6 downto 0) 
    );
end decodificador_7seg;

architecture hardware of decodificador_7seg is
begin
    -- O mapeamento OBRIGATÓRIO para a DE2-115 obedece a ordem invertida: "g f e d c b a"
    -- 0 significa LED aceso, 1 significa LED apagado.
    with bin select
        seg <= 
            "1000000" when "0000", -- 0: Apaga apenas 'g'
            "1111001" when "0001", -- 1: Acende 'b','c'
            "0100100" when "0010", -- 2: Acende 'a','b','d','e','g'
            "0110000" when "0011", -- 3: Acende 'a','b','c','d','g'
            "0011001" when "0100", -- 4: Acende 'b','c','f','g'
            "0010010" when "0101", -- 5: Acende 'a','c','d','f','g'
            "0000010" when "0110", -- 6: Acende 'a','c','d','e','f','g'
            "1111000" when "0111", -- 7: Acende 'a','b','c'
            "0000000" when "1000", -- 8: Acende todos
            "0010000" when "1001", -- 9: Acende 'a','b','c','d','f','g'
            "0001000" when "1010", -- A: Acende 'a','b','c','e','f','g'
            "0000011" when "1011", -- b: Acende 'c','d','e','f','g'
            "1000110" when "1100", -- C: Acende 'a','d','e','f'
            "0100001" when "1101", -- d: Acende 'b','c','d','e','g'
            "0000110" when "1110", -- E: Acende 'a','d','e','f','g'
            "0001110" when "1111", -- F: Acende 'a','e','f','g'
            "1111111" when others; -- Apaga tudo por segurança
end hardware;