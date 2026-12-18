library ieee;
use ieee.std_logic_1164.all;

entity lab10_tb is
end lab10_tb;

architecture sim of lab10_tb is
    -- Declaração do componente a ser testado 
    component lab10
        port (
            KEY  : in  std_logic_vector(3 downto 0);
            SW   : in  std_logic_vector(0 downto 0);
            LEDR : out std_logic_vector(3 downto 0);
            HEX0 : out std_logic_vector(6 downto 0)
        );
    end component;

    -- Sinais internos para conectar ao DUT
    -- Inicializando botões em '1' (soltos) e chave em '0' (desligada)
    signal KEY_tb  : std_logic_vector(3 downto 0) := "1111";
    signal SW_tb   : std_logic_vector(0 downto 0) := "0";
    signal LEDR_tb : std_logic_vector(3 downto 0);
    signal HEX0_tb : std_logic_vector(6 downto 0);

begin
    -- Instanciação do componente
    uut: lab10 port map (
        KEY  => KEY_tb,
        SW   => SW_tb,
        LEDR => LEDR_tb,
        HEX0 => HEX0_tb
    );

    -- Processo de estímulos
    stim_proc: process
    begin
        -- 1. Teste de Reset Inicial
        KEY_tb(0) <= '0'; -- Aperta botão de reset
        wait for 40 ns;
        KEY_tb(0) <= '1'; -- Solta botão de reset
        wait for 20 ns;

        -- 2. Liga o Enable
        SW_tb(0) <= '1';
        wait for 20 ns;

        -- 3. Simula apertos no KEY(3) para contar (ex: 5 vezes)
        for i in 1 to 5 loop
            KEY_tb(3) <= '0'; -- Aperta (contador incrementa)
            wait for 20 ns;
            KEY_tb(3) <= '1'; -- Solta
            wait for 20 ns;
        end loop;

        -- 4. Teste de desativar o Enable
        SW_tb(0) <= '0'; -- Desliga enable
        wait for 20 ns;
        
        -- Aperta KEY(3) mais duas vezes (não deve contar)
        for i in 1 to 2 loop
            KEY_tb(3) <= '0';
            wait for 20 ns;
            KEY_tb(3) <= '1';
            wait for 20 ns;
        end loop;

        -- 5. Teste de Reset durante a operação
        KEY_tb(0) <= '0'; -- Aperta reset
        wait for 20 ns;
        KEY_tb(0) <= '1'; -- Solta reset
        
        wait; -- Finaliza a simulação
    end process;

end sim;