library IEEE;
use ieee.std_logic_1164.all;

-- Define as portas físicas desta peça
entity meio_somador is
    port (
        a, b: in std_logic;        -- Recebe dois bits para somar
        sum, carry: out std_logic  -- Devolve a soma e o vai-um
    );
end meio_somador;

-- Define a matemática (comportamento) desta peça
architecture hardware of meio_somador is
begin
    sum <= a xor b;    -- A soma binária de 1 bit é resolvida com a porta lógica XOR
    carry <= a and b;  -- O vai-um só acontece se A "E" B forem 1 (porta AND)
end hardware;