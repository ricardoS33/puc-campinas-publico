library IEEE;
use ieee.std_logic_1164.all;
use work.pacote_ula.all; -- Chama o catálogo para usar o somador_completo

entity somador_4bits is
    port (
        a, b : in std_logic_vector(3 downto 0);
        cin  : in std_logic;
        sum  : out std_logic_vector(3 downto 0);
        cout : out std_logic
    );
end somador_4bits;

architecture hardware of somador_4bits is --somador usado 4x para cada par de bits

    signal c1, c2, c3 : std_logic;

begin

    FA0: somador_completo port map (
        a     => a(0), 
        b     => b(0), 
        cin   => cin, 
        sum   => sum(0), 
        cout  => c1
    );

    FA1: somador_completo port map (
        a     => a(1), 
        b     => b(1), 
        cin   => c1, 
        sum   => sum(1), 
        cout  => c2
    );

    FA2: somador_completo port map (
        a     => a(2), 
        b     => b(2), 
        cin   => c2, 
        sum   => sum(2), 
        cout  => c3
    );

    FA3: somador_completo port map (
        a     => a(3), 
        b     => b(3), 
        cin   => c3, 
        sum   => sum(3), 
        cout  => cout
    );

end hardware;