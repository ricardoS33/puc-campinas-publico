TITLE HEXOUBIN
.MODEL SMALL
.STACK 100h
.DATA
    MSG1   DB 'Voce vai querer digitar um binario (0) ou um hexadecimal (1)? $'
    MSG11  DB 10,13,'Voce vai querer que a saida seja binaria (0) ou hexadecimal (1)? $'
    MSG2   DB 10,13,'Digite o numero: $'
    MSG3   DB 10,13,'O valor convertido eh: $'
.CODE
MAIN PROC
    MOV AX,@DATA        ; Carrega o segmento de dados
    MOV DS,AX           ; Inicializa DS para acessar variáveis em .DATA

    ; --- Escolha do tipo de entrada
    MOV AH,09h
    MOV DX,OFFSET MSG1
    INT 21h             ; Exibe MSG1

    MOV AH,01h          ; Função 01h -> lê caractere do teclado
    INT 21h
    SUB AL,'0'          ; Converte ASCII '0' ou '1' em valor numérico (0 ou 1)
    MOV BL,AL           ; Salva a escolha em BL

    MOV AH,09h          ; Exibe a próxima mensagem
    MOV DX,OFFSET MSG2
    INT 21h

    CMP BL,0            ; Se usuário escolheu 0 (binário)...
    JE LE_BINARIO       ; Vai para leitura de binário
    
    CALL READH          ; Caso contrário, chama leitura de hexadecimal
    JMP ESCOLHE_SAIDA   ; Depois vai para escolha de saída
LE_BINARIO:
    CALL READB          ; Chama leitura de binário

ESCOLHE_SAIDA:
    ; --- Escolha do tipo de saída ---
    MOV AH,09h
    MOV DX,OFFSET MSG11 ; Mostra mensagem sobre saída
    INT 21h

    MOV AH,01h          ; Lê caractere de saída (0=binário, 1=hexadecimal)
    INT 21h
    SUB AL,'0'          ; Converte ASCII para número
    
    MOV CH,AL           ; Salva a escolha em CH
    MOV AH,09h
    MOV DX,OFFSET MSG3  ; Exibe MSG3
    INT 21h
    
    CMP CH,0            ; Se saída escolhida foi 0...
    JE IMPRIME_BINARIO  ; Imprime em binário

    CALL PRINTH         ; Caso contrário, imprime em hexadecimal
    JMP FIM_PROGRAMA
IMPRIME_BINARIO:
    CALL PRINTB         ; Chama impressão binária
    
FIM_PROGRAMA:
    MOV AH,4Ch          ; Função 4Ch -> encerra o programa
    INT 21h
MAIN ENDP

; ===================================================================
; Leitura de número binário (lê até o usuário pressionar Enter)
READB PROC
    XOR BX,BX           ; Zera BX para acumular os bits
    MOV CX,16          ; Limita a leitura a 16 bits
PEDIR:
    MOV AH,01h          ; Pede um caractere
    INT 21h
    CMP AL,0Dh          ; Compara com 'Enter'
    JE FIM_READB        ; Se for igual, vai para o final
    SUB AL,'0'          ; Transforma o caractere '0' ou '1' em número 0 ou 1
    SHL BX,1            ; Desloca um bit para a esquerda para abrir espaço
    OR  BL,AL           ; Adiciona o novo bit no final de BX
    LOOP PEDIR           ; Pula para pedir o caractere novamente
FIM_READB:
    RET
READB ENDP

; ===================================================================
; Leitura de número hexadecimal (lê até 4 dígitos ou 'Enter')
READH PROC
    XOR BX,BX           ; Zera BX (acumulador)
    MOV CX,4            ; Contador para ler até 4 dígitos hex
INICIO:
    MOV AH,01h
    INT 21h
    CMP AL,0Dh          ; Compara com 'Enter'
    JE FIM_READH        ; Pula para o final se for igual
    
    CMP AL,'9'          ; Compara para ver se eh uma letra
    JG LETRA            ; Se for maior, pula para a secao de letras
    AND AL,0Fh          ; Converte o caractere '0'-'9' em número
    JMP ROTACIONA       ; Pula para a secao rotaciona
LETRA:
    SUB AL,37h          ; Converte o caractere 'A'-'F' em 10-15
ROTACIONA:
    MOV AH,0            ; Zera AH para não interferir no OR com BX
    SHL BX,4            ; Desloca 4 bits para a esquerda para abrir espaço para o novo dígito
    OR  BX,AX           ; Adiciona o novo dígito ao registrador
    DEC CX
    JNZ INICIO          ; Se o contador não for zero, continua
FIM_READH:
    RET
READH ENDP

; ===================================================================
; Imprime o valor de 16 bits em BX como binário
PRINTB PROC
    MOV CX,16           ; Move 16 para o contador (16 bits)
PARTE1:
    ROL BX,1            ; Rotaciona bx para a esquerda, o bit mais significativo vai para a Carry Flag
    JNC PARTE2          ; Pula se não houver carry (bit era 0)
    MOV DL,'1'          ; Se houve carry (bit era 1), prepara para imprimir '1'
    JMP PARTE3
PARTE2:
    MOV DL,'0'          ; Se não houve carry (bit era 0), prepara para imprimir '0'
PARTE3:
    MOV AH,02h
    INT 21h             ; Imprime o caractere ('1' ou '0')
    LOOP PARTE1         ; Decrementa CX e volta ao loop até imprimir os 16 bits
    RET
PRINTB ENDP

; ===================================================================
; Imprime o valor de 16 bits em BX como hexadecimal
PRINTH PROC
    MOV CX, 4           ; Define o contador de loop para 4 (4 dígitos hex)
PRINTH_LOOP:
    PUSH BX             ; Salva o estado atual de BX
    
    MOV DL, BH          ; Pega o byte mais significativo de BX (ex: B1 de B1AC)
    SHR DL, 4           ; Desloca 4 bits para a direita para isolar o dígito mais alto (ex: B)
    
    ADD DL, '0'         ; Converte para ASCII (assume que é número)
    CMP DL, '9'         ; Compara para ver se é maior que '9'
    JLE PRINTH_IMPRIME  ; Se for número, pula para imprimir
    ADD DL, 7           ; Se for letra ('A'-'F'), corrige o valor somando 7
    
PRINTH_IMPRIME:
    MOV AH, 02h
    INT 21h             ; Imprime o dígito
    
    POP BX              ; Restaura o valor original de BX
    SHL BX, 4           ; Desloca BX 4 bits para a esquerda para que o próximo dígito se torne o mais significativo
    
    LOOP PRINTH_LOOP    ; Repete para os 4 dígitos
    RET
PRINTH ENDP

END MAIN