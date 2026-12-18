library IEEE;
use ieee.std_logic_1164.all;

use work.pacote_ula.all; 

entity multiplicador_2bits is
    port (
        a, b : in std_logic_vector(1 downto 0); -- Entram apenas os 2 bits menos significativos
        prod : out std_logic_vector(3 downto 0) -- Sai o resultado de 4 bits
    );
end multiplicador_2bits;

architecture hardware of multiplicador_2bits is

    -- Fios para os produtos parciais das portas AND
    signal p_parcial_0, p_parcial_1, p_parcial_2, p_parcial_3 : std_logic;
    
    -- Fio para guardar o "vai um" do primeiro meio_somador
    signal carry_interno : std_logic;

begin

    -- 1. Gerando os produtos parciais (Lógica AND)
    p_parcial_0 <= a(0) and b(0);
    p_parcial_1 <= a(1) and b(0);
    p_parcial_2 <= a(0) and b(1);
    p_parcial_3 <= a(1) and b(1);

    -- 2. Montando o resultado final
    
    -- O bit 0 desce direto
    prod(0) <= p_parcial_0;
    
    -- Instanciando o PRIMEIRO meio_somador. 
    -- Conectamos os produtos cruzados (A1B0 e A0B1) nas entradas 'a' e 'b' da peça.
    -- O 'sum' vai para o bit 1 da resposta final, e o 'carry' vai para o nosso fio interno.
    FA1: meio_somador port map (
        a     => p_parcial_1, 
        b     => p_parcial_2, 
        sum   => prod(1), 
        carry => carry_interno
    );

    -- Instanciando o SEGUNDO meio_somador.
    -- Conectamos o último produto (A1B1) e o carry do passo anterior nas entradas.
    -- O 'sum' vai para o bit 2, e o 'carry' final vai direto para o bit 3 da resposta.
    FA2: meio_somador port map (
        a     => p_parcial_3, 
        b     => carry_interno, 
        sum   => prod(2), 
        carry => prod(3)
    );

end hardware;