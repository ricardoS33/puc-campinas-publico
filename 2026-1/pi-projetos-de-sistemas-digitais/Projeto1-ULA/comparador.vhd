library IEEE;
use ieee.std_logic_1164.all;

entity comparador is
    port (
        a, b : in std_logic_vector(3 downto 0); -- Entradas de 4 bits
        equ  : out std_logic;                   -- Saída Igual
        grt  : out std_logic;                   -- Saída Maior (Greater)
        lst  : out std_logic                    -- Saída Menor (Less)
    );
end comparador;

architecture hardware of comparador is

    -- Fios internos para guardar se cada par de bits é igual (usando XNOR)
    signal x3, x2, x1, x0 : std_logic;

begin

    -- 1. Verificando a igualdade bit a bit
    x3 <= a(3) xnor b(3);
    x2 <= a(2) xnor b(2);
    x1 <= a(1) xnor b(1);
    x0 <= a(0) xnor b(0);

    -- 2. Lógica do EQU (Todos os bits precisam ser iguais)
    equ <= x3 and x2 and x1 and x0;

    -- 3. Lógica do GRT (Maior)
    -- A > B se:
    -- O bit 3 de A for 1 e B for 0, OU
    -- Os bits 3 forem iguais E o bit 2 de A for 1 e B for 0, OU ...
    grt <= (a(3) and not b(3)) or 
           (x3 and a(2) and not b(2)) or 
           (x3 and x2 and a(1) and not b(1)) or 
           (x3 and x2 and x1 and a(0) and not b(0));

    -- 4. Lógica do LST (Menor)
    -- A < B se:
    -- O bit 3 de A for 0 e B for 1, OU ...
    lst <= (not a(3) and b(3)) or 
           (x3 and not a(2) and b(2)) or 
           (x3 and x2 and not a(1) and b(1)) or 
           (x3 and x2 and x1 and not a(0) and b(0));

end hardware;