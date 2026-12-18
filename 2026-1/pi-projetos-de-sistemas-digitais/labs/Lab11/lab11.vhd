LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.std_logic_unsigned.all;

ENTITY lab11 IS
    PORT (
        CLOCK_50 : IN  STD_LOGIC;                    -- Clock de 50MHz 
        KEY      : IN  STD_LOGIC_VECTOR(3 DOWNTO 0); -- Botões
        SW       : IN  STD_LOGIC_VECTOR(0 DOWNTO 0); -- Switch
        HEX0     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- Display
        LEDR     : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)  -- LEDs
    );
END lab11;

ARCHITECTURE rtl OF lab11 IS

    -- Sinais internos para o Filtro 
    TYPE state_type IS (SOLTO, PRESSIONADO);
    SIGNAL state : state_type := SOLTO;
    
    -- para lidar com botões mais velhos/desgastados na placa.
    SIGNAL contador_tempo : INTEGER RANGE 0 TO 2499999 := 0;
    CONSTANT LIMIAR : INTEGER := 2499999;
    
    -- O sinal "botao_limpo" agora começa inicializado
    SIGNAL botao_limpo : STD_LOGIC := '0';

    -- Sinal interno para o Contador
    SIGNAL Count : STD_LOGIC_VECTOR(3 DOWNTO 0) := "0000";

BEGIN

    -------------------------------------------------------------------
    -- BLOCO 1: O FILTRO (Debouncer) Protegido contra Glitches
    PROCESS (CLOCK_50, KEY(0))
    BEGIN
        IF KEY(0) = '0' THEN
            state <= SOLTO;
            contador_tempo <= 0;
            botao_limpo <= '0'; -- Zera o flip-flop do botão limpo
            
        ELSIF rising_edge(CLOCK_50) THEN
            CASE state IS
                WHEN SOLTO =>
                    botao_limpo <= '0'; -- O sinal fica cravado no flip-flop, sem ruídos
                    IF KEY(3) = '0' THEN -- Pressionando
                        IF contador_tempo = LIMIAR THEN
                            state <= PRESSIONADO;
                            contador_tempo <= 0;
                        ELSE
                            contador_tempo <= contador_tempo + 1;
                        END IF;
                    ELSE
                        contador_tempo <= 0;
                    END IF;

                WHEN PRESSIONADO =>
                    botao_limpo <= '1'; -- O sinal fica cravado no flip-flop, sem ruídos
                    IF KEY(3) = '1' THEN -- Soltando
                        IF contador_tempo = LIMIAR THEN
                            state <= SOLTO;
                            contador_tempo <= 0;
                        ELSE
                            contador_tempo <= contador_tempo + 1;
                        END IF;
                    ELSE
                        contador_tempo <= 0;
                    END IF;
            END CASE;
        END IF;
    END PROCESS;


    -------------------------------------------------------------------
    -- BLOCO 2: O CONTADOR E DISPLAY (Lab 10)
    PROCESS (botao_limpo, KEY(0))
    BEGIN
        IF KEY(0) = '0' THEN
            Count <= "0000";

        ELSIF rising_edge(botao_limpo) THEN 
            IF SW(0) = '1' THEN
                Count <= Count + 1;
            END IF;
        END IF;
    END PROCESS;
    
    LEDR <= Count;

    WITH Count SELECT
        HEX0 <= "1000000" WHEN "0000", 
                "1111001" WHEN "0001",  
                "0100100" WHEN "0010",  
                "0110000" WHEN "0011",
                "0011001" WHEN "0100",  
                "0010010" WHEN "0101",  
                "0000010" WHEN "0110",  
                "1111000" WHEN "0111",  
                "0000000" WHEN "1000",  
                "0010000" WHEN "1001",  
                "0001000" WHEN "1010",  
                "0000011" WHEN "1011",  
                "1000110" WHEN "1100",  
                "0100001" WHEN "1101",  
                "0000110" WHEN "1110",  
                "0001110" WHEN "1111",  
                "1111111" WHEN OTHERS;  

END rtl;