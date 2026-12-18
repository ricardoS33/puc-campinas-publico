TITLE IMPBIN
.MODEL SMALL
.STACK 100h
.DATA
    
    VALOR_A_IMPRIMIR DW 0B1ACh  ; Ex: 1011000110101100b, para teste, um valor é carregado em BX.
.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV BX, VALOR_A_IMPRIMIR    ; Carrega o valor de exemplo em BX.

    ; O algoritmo executa um loop 16 vezes, uma para cada bit.
    MOV CX, 16                  ; Inicializa o contador de loop para 16 bits.

IMPRIME_LOOP:
    ; Rotação de BX à esquerda 1 casa binária (MSB vai para o CF).
    ROL BX, 1                   ; Rotaciona o bit mais à esquerda para o Carry Flag (CF).

    ; Verifica se CF = 1.
    JNC IMPRIME_ZERO            ; Se CF não for 1 (for 0), pula para imprimir '0'.

    ; THEN exibir no monitor caracter "1".
    MOV DL, '1'                 ; Prepara o caractere '1' para impressão.
    JMP EXIBE_CARACTERE

IMPRIME_ZERO:
    ; ELSE exibir no monitor caracter "0".
    MOV DL, '0'                 ; Prepara o caractere '0' para impressão.

EXIBE_CARACTERE:
    MOV AH, 02h                 ; Função do DOS para exibir um caractere.
    INT 21h

    LOOP IMPRIME_LOOP           ; Decrementa CX e repete o loop até CX ser 0.

    ; Finaliza o programa.
    MOV AH, 4Ch
    INT 21h
MAIN ENDP
END MAIN