library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Lab02_2 is
    Port ( 
        x1, x2, x3, x4 : in  STD_LOGIC;
        f2             : out STD_LOGIC
    );
end Lab02_2;

architecture Behavioral of Lab02_2 is
begin
    -- Simplificação: f2 = (x1 diferente de x3) AND (x2 diferente de x4)
    -- Em portas lógicas: (x1 XOR x3) AND (x2 XOR x4)
    f2 <= (x1 xor x3) and (x2 xor x4);
end Behavioral;