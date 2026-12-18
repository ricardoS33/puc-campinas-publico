LIBRARY ieee;
USE ieee.std_logic_1164.all;


entity Lab02 is
    Port ( 
        x1, x2, x3, x4 : in  STD_LOGIC;
        f1             : out STD_LOGIC
    );
end Lab02;

architecture Behavioral of Lab02 is
begin
    -- Simplificação: f1 = (x1 == x3) AND (x2 == x4)
    -- Em portas lógicas: (x1 XNOR x3) AND (x2 XNOR x4)
    f1 <= (x1 xnor x3) and (x2 xnor x4);
end Behavioral;