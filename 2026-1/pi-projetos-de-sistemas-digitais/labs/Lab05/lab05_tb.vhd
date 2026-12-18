library ieee;
use ieee.std_logic_1164.all;

entity lab05_tb is
end entity lab05_tb;

architecture tb of lab05_tb is

    signal vetor_e : std_logic_vector(2 downto 0);
    signal vetor_s : std_logic_vector(1 downto 0);

begin

uut: entity work.lab05
port map(
    SW  => vetor_e,
    LDR => vetor_s
);

process
begin

    vetor_e <= "000";
    wait for 100 ps;

    vetor_e <= "001";
    wait for 100 ps;

    vetor_e <= "010";
    wait for 100 ps;

    vetor_e <= "011";
    wait for 100 ps;

    vetor_e <= "100";
    wait for 100 ps;

    vetor_e <= "101";
    wait for 100 ps;

    vetor_e <= "110";
    wait for 100 ps;

    vetor_e <= "111";
    wait for 100 ps;

    wait;

end process;

end architecture tb;