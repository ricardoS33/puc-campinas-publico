library IEEE;
use ieee.std_logic_1164.all;

-- Criação do "catálogo" chamado adder
package adder is
    
    -- Apresenta o meio somador para o sistema
    component meio_somador is
        port (
            a, b: in std_logic;         -- Entradas: 2 bits simples
            sum, carry: out std_logic   -- Saídas: resultado da soma e o "vai-um"
        );
    end component;

    -- Apresenta o somador completo para o sistema
    component somador_completo is
        port (
            a, b, cin: in std_logic;    -- Entradas: 2 bits + o "vem-um" (cin) da casa anterior
            sum, cout: out std_logic    -- Saídas: resultado da soma e o "vai-um" (cout)
        );
    end component;

end package adder;