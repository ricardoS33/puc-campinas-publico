library IEEE;
use ieee.std_logic_1164.all;

-- Define as portas físicas desta peça
entity somador_completo is
    port (
        a, b, cin: in std_logic;  -- Recebe 2 bits + o vai-um da conta anterior (cin)
        sum, cout: out std_logic  -- Devolve a soma e o vai-um novo (cout)
    );
end somador_completo;

-- Define a matemática (comportamento) desta peça
architecture hardware of somador_completo is
begin
    -- A soma agora precisa considerar os 3 pinos de entrada
    sum <= a xor b xor cin;
    
    -- O novo vai-um acontece se a e b forem 1, ou se o (a xor b) for 1 junto com o cin
    cout <= (a and b) or (cin and (a xor b));
end hardware;