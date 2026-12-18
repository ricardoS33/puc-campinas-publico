library ieee;
use ieee.std_logic_1164.all;

entity lab07 is
    port(
        SW   : in std_logic_vector(2 downto 0);
        hex7 : out std_logic_vector(0 to 6);
        hex5 : out std_logic_vector(0 to 6);
        hex3 : out std_logic_vector(0 to 6);
        hex1 : out std_logic_vector(0 to 6)
    );
end lab07;

architecture logica of lab07 is
    signal SOMA: std_logic_vector (1 downto 0);
    signal a, b, cin: std_logic;
    signal axorb: std_logic;

begin
    a <= SW(2);
    b <= SW(1);
    cin <= SW(0);
    axorb <= a xor b;

    SOMA(0) <= axorb xor cin; -- soma
    SOMA(1) <= (cin and axorb) or (a and b); --carry out

    with SW(0) select
        HEX7 <= "0000001" when '0',
                "1001111" when '1',
                "0000001" when others;

    with SW(1) select
        HEX5 <= "0000001" when '0',
                "1001111" when '1',
                "0000001" when others;

    with SW(2) select
        HEX3 <= "0000001" when '0',
                "1001111" when '1',
                "0000001" when others;

    with SOMA select
        HEX1 <= "0000001" when "00",
                "1001111" when "01",
                "0010010" when "10",
                "0000110" when "11",
                "1111111" when others;

end logica;