library IEEE;
use ieee.std_logic_1164.all;
use work.pacote_ula.all; -- O pacote com todos os componentes

entity ula_principal is
    port (
        -- Entradas físicas da placa FPGA
        SW   : in std_logic_vector(10 downto 0);
        
        -- Saídas físicas (LEDs vermelhos)
        LEDR : out std_logic_vector(5 downto 0);
        
        -- Saídas físicas (Displays de 7 Segmentos)
        HEX6 : out std_logic_vector(6 downto 0); -- Result
        HEX4 : out std_logic_vector(6 downto 0); -- A
        HEX2 : out std_logic_vector(6 downto 0); -- B
        HEX0 : out std_logic_vector(6 downto 0)  -- AluOp (seletor)
    );
end ula_principal;

architecture estrutural of ula_principal is

    -- 1. Sinais de Entrada
    signal a, b       : std_logic_vector(3 downto 0);
    signal alu_op     : std_logic_vector(2 downto 0);
    signal alu_op_4b  : std_logic_vector(3 downto 0); -- AluOp ajustado para o decodificador
    signal b_invertido: std_logic_vector(3 downto 0); -- Usado na subtração

    -- 2. Sinais de Saída das Operações
    signal res_and, res_or, res_not : std_logic_vector(3 downto 0);
    signal res_add, res_sub, res_mul: std_logic_vector(3 downto 0);
    
    -- 3. Sinais de Status das Operações Aritméticas
    signal cout_add, cout_sub       : std_logic;
    signal ovf_add, ovf_sub         : std_logic;
    
    -- 4. Sinais do Comparador
    signal equ_out, grt_out, lst_out: std_logic;
    
    -- 5. Sinais de operações e saídas dos somadores completos 
    signal result_final : std_logic_vector(3 downto 0);
    signal cout_final   : std_logic;
    signal ovf_final    : std_logic;

begin

    -- MAPEAMENTO DAS ENTRADAS
    a      <= SW(10 downto 7);
    b      <= SW(6 downto 3);
    alu_op <= SW(2 downto 0);
    
    b_invertido <= not b; -- Preparação para o Complemento de 2 (para o SUB)

    -- OPERAÇÕES LÓGICAS (Circuito Principal)
    res_and <= a and b;
    res_or  <= a or b;
    res_not <= not b;

    -- INSTANCIAÇÃO DOS COMPONENTES 
    -- ADD: Soma normal, cin = 0
    ADD_INST: somador_4bits port map (
        a => a, b => b, cin => '0', sum => res_add, cout => cout_add
    );

    -- SUB: Complemento de 2 (Inverte B e soma 1 no cin)
    SUB_INST: somador_4bits port map (
        a => a, b => b_invertido, cin => '1', sum => res_sub, cout => cout_sub
    );

    -- MUL: Multiplica os 2 bits menos significativos
    MUL_INST: multiplicador_2bits port map (
        a => a(1 downto 0), b => b(1 downto 0), prod => res_mul
    );

    -- COMP: Compara A e B
    COMP_INST: comparador port map (
        a => a, b => b, equ => equ_out, grt => grt_out, lst => lst_out
    );

    -- LÓGICA DE OVERFLOW (Transbordamento Sinalizado)
    -- Ocorre quando a soma de dois números de mesmo sinal resulta em um sinal oposto
    ovf_add <= (a(3) and b(3) and not res_add(3)) or (not a(3) and not b(3) and res_add(3));   
    ovf_sub <= (a(3) and b_invertido(3) and not res_sub(3)) or (not a(3) and not b_invertido(3) and res_sub(3));

	 
  
    -- Seletor de saídas
    with alu_op select
        result_final <= "0000"  when "000", -- NOP
                        res_and when "001", -- AND
                        res_or  when "010", -- OR
                        res_not when "011", -- NOT
                        res_add when "100", -- ADD
                        res_sub when "101", -- SUB
                        res_mul when "110", -- MUL
                        "0000"  when "111", -- COMP
                        "0000"  when others;

    -- Seleciona o CARRY OUT (Apenas para ADD e SUB)
    with alu_op select
        cout_final <= cout_add when "100",
                      cout_sub when "101",
                      '0'      when others;

    -- Seleciona o OVERFLOW (Apenas para ADD e SUB)
    with alu_op select
        ovf_final <= ovf_add when "100",
                     ovf_sub when "101",
                     '0'     when others;

    -- DECODIFICADORES DE 7 SEGMENTOS
    -- Ajusta o AluOp para 4 bits (ex: "101" vira "0101")
    alu_op_4b <= '0' & alu_op; 

    DISP_ALUOP: decodificador_7seg port map (bin => alu_op_4b,    seg => HEX0);
    DISP_B:     decodificador_7seg port map (bin => b,            seg => HEX2);
    DISP_A:     decodificador_7seg port map (bin => a,            seg => HEX4);
    DISP_RES:   decodificador_7seg port map (bin => result_final, seg => HEX6);

    -- SINALIZAÇÕES E STATUS (LEDs Vermelhos)
    LEDR(0) <= cout_final; -- LDR0: Cout
    
     -- LDR1: Zero. Acende se o result_final for 0000, EXCETO na operação NOP ("000")
    LEDR(1) <= '1' when (result_final = "0000" and alu_op /= "000") else '0';
    
    LEDR(2) <= ovf_final;  -- LDR2: Overflow[cite: 1]

    -- As luzes de comparação (LDR3, LDR4, LDR5) só acendem se a operação "COMP" estiver selecionada ("111")
    LEDR(3) <= equ_out when alu_op = "111" else '0'; -- LDR3: Equ
    LEDR(4) <= grt_out when alu_op = "111" else '0'; -- LDR4: Grt
    LEDR(5) <= lst_out when alu_op = "111" else '0'; -- LDR5: Lst

end estrutural;