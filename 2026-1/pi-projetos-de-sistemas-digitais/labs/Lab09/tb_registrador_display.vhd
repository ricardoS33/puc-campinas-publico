library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_registrador_display is
-- Testbench não possui portas
end tb_registrador_display;

architecture behavior of tb_registrador_display is

    -- Declaração do componente agora usa CLOCK_50 (STD_LOGIC)
    component registrador_display
    Port ( 
        CLOCK_50 : in  STD_LOGIC;
        SW       : in  STD_LOGIC_VECTOR (4 downto 0);
        HEX1     : out STD_LOGIC_VECTOR (6 downto 0)
    );
    end component;

    -- Sinais internos para conectar ao componente
    signal CLOCK_50 : STD_LOGIC := '0';
    signal SW       : STD_LOGIC_VECTOR (4 downto 0) := (others => '0');
    signal HEX1     : STD_LOGIC_VECTOR (6 downto 0);

    -- Período de 20ns equivale a 50MHz (1 / 50.000.000)
    constant clk_period : time := 20 ns;

begin

    -- Instanciação do Componente
    uut: registrador_display PORT MAP (
          CLOCK_50 => CLOCK_50,
          SW       => SW,
          HEX1     => HEX1
    );

    -- Processo de geração do Clock contínuo
    clk_process :process
    begin
        CLOCK_50 <= '0';
        wait for clk_period/2;
        CLOCK_50 <= '1';
        wait for clk_period/2;
    end process;

    -- Testes
    stim_proc: process
    begin
        -- Espera inicial
        wait for 20 ns;

        -- TESTE 1: Mudar o dado para "0101" (5) SEM ligar o Enable (SW4 = 0)
        SW(4) <= '0';
        SW(3 downto 0) <= "0101"; 
        wait for 40 ns;
        -- Esperado: O registrador não atualiza. Display mostra '0'.

        -- TESTE 2: Ligar o Enable (SW4 = 1) com o mesmo dado ("0101")
        SW(4) <= '1';
        wait for 40 ns;
        -- Esperado: O registrador atualiza instantaneamente (pois o clock já está pulsando). Mostra '5'.

        -- TESTE 3: Mudar o dado para "1010" (A) com o Enable ainda ligado
        SW(3 downto 0) <= "1010"; 
        wait for 40 ns;
        -- Esperado: O registrador atualiza novamente de forma instantânea. Mostra 'A'.

        -- TESTE 4: Desligar o Enable (SW4 = 0) e tentar mudar o dado para "1111" (F)
        SW(4) <= '0';
        SW(3 downto 0) <= "1111"; 
        wait for 40 ns;
        -- Esperado: O registrador ignora a mudança (pois Enable = 0). Mantém o 'A'.

        wait;
    end process;

end behavior;