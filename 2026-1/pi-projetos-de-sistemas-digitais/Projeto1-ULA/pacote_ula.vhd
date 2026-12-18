library IEEE;
use ieee.std_logic_1164.all;

package pacote_ula is --declarações dos components de todo projeto
    
    -- 1. Meio Somador
    component meio_somador is
        port (
            a, b: in std_logic;
            sum, carry: out std_logic
        );
    end component;

    -- 2. Somador Completo
    component somador_completo is
        port (
            a, b, cin: in std_logic;    
            sum, cout: out std_logic    
        );
    end component;

    -- 3. Somador de 4 Bits
    component somador_4bits is
        port (
            a, b : in std_logic_vector(3 downto 0);
            cin  : in std_logic;
            sum  : out std_logic_vector(3 downto 0);
            cout : out std_logic
        );
    end component;

    -- 4. Multiplicador de 2 Bits
    component multiplicador_2bits is
        port (
            a, b : in std_logic_vector(1 downto 0);
            prod : out std_logic_vector(3 downto 0)
        );
    end component;

    -- 5. Comparador
    component comparador is
        port (
            a, b : in std_logic_vector(3 downto 0);
            equ  : out std_logic;
            grt  : out std_logic;
            lst  : out std_logic
        );
    end component;

    -- 6. Decodificador de 7 Segmentos
    component decodificador_7seg is
        port (
            bin : in std_logic_vector(3 downto 0);
            seg : out std_logic_vector(6 downto 0)
        );
    end component;

end package pacote_ula;