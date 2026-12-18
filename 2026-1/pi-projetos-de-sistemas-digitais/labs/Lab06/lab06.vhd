library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity lab06 is
    Port (
        SW   : in  STD_LOGIC_VECTOR (3 downto 0); -- x1 (SW3), x2 (SW2), x3 (SW1), x4 (SW0)
        LEDR : out STD_LOGIC_VECTOR (0 downto 0); -- Representa f3
        LEDG : out STD_LOGIC_VECTOR (7 downto 7)  -- Representa f4
    );
end lab06;

architecture Behavioral of lab06 is
    -- Sinal interno para o termo comum P1
    signal p1_internal : STD_LOGIC;
begin

    -- Mapeamento das Entradas:
    -- SW(3) = x1
    -- SW(2) = x2
    -- SW(1) = x3
    -- SW(0) = x4

    -- Cálculo de P1: (not x1) and x2 and x3 and (not x4)
    p1_internal <= (NOT SW(0) AND SW(1) AND SW(2) AND NOT SW(3));
	 
    -- Função f3 (Mapeada para LEDR 0):
    -- Equação: (not x1 and x4) or (x1 and x2 and x4) or P1
    LEDR(0) <= ((p1_internal OR (NOT SW(0) AND SW(3))) OR (SW(0) AND SW(1) AND SW(3)));

    -- Função f4 (Mapeada para LEDG 7):
    -- Equação: (x1 and x2 and x4) or P1 or (not x2 and x4)
    LEDG(7) <= (p1_internal OR (SW(0) AND SW(1) AND SW(3)) OR (NOT SW(1) AND SW(3)));

end Behavioral;