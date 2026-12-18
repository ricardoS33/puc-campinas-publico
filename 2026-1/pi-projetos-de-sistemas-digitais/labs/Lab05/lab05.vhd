LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY lab05 IS
PORT(
    SW  : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
    LDR : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
);
END lab05;

ARCHITECTURE soma OF lab05 IS
BEGIN

LDR(0) <= SW(0) XOR SW(1) XOR SW(2);

LDR(1) <= (SW(0) AND SW(1)) OR
          (SW(0) AND SW(2)) OR
          (SW(1) AND SW(2));

END soma;LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY lab05 IS
PORT(
    SW  : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
    LDR : OUT STD_LOGIC_VECTOR(1 DOWNTO 0)
);
END lab05;

ARCHITECTURE soma OF lab05 IS
BEGIN

LDR(0) <= SW(0) XOR SW(1) XOR SW(2);

LDR(1) <= (SW(0) AND SW(1)) OR
          (SW(0) AND SW(2)) OR
          (SW(1) AND SW(2));

END soma;