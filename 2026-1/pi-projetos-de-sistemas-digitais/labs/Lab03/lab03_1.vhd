library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Entidade com as entradas x1, x2, x3 e as saídas f1, f2
entity lab_3 is
    Port ( 
        x1 : in  STD_LOGIC;
        x2 : in  STD_LOGIC;
        x3 : in  STD_LOGIC;
        f1 : out STD_LOGIC;
        f2 : out STD_LOGIC
    );
end lab_3;

architecture vhdl_f1f2 of lab_3 is
begin

    -- Implementação da Função f1 = (x1 + x2)x3 + x2
    -- Em VHDL: + é OR, e a multiplicação (implícita) é AND
	-- Funçao 1
    f1 <= ((x1 or x2) and x3) or x2;

    -- Implementação da Função f2 = x1.x2.x3 + x1.x2'.x3 + x1'.x2.x3 + x1.x2.x3' + x1'.x2.x3'
    -- X' representa o NOT
	-- Função 2
    f2 <= (x1 and x2 and x3) or 
          (x1 and (not x2) and x3) or 
          ((not x1) and x2 and x3) or 
          (x1 and x2 and (not x3)) or 
          ((not x1) and x2 and (not x3));

end vhdl_f1f2;