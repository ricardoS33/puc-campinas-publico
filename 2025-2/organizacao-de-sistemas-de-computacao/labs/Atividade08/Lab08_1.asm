TITLE LERBIN
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC
    ; O algoritmo pede para limpar BX antes de começar.
    XOR BX, BX              ; Zera o registrador BX para começar o armazenamento.
    MOV CX, 16              ; Contador para o máximo de 16 bits.
LE_CARACTERE:
    ; Entra com um caractere "0" ou "1".
    MOV AH, 01h             ; Função do DOS para ler um caractere 
    INT 21h

    ; O loop continua enquanto o caractere for diferente de CR (Enter).
    CMP AL, 0Dh             ; Compara o caractere lido com Carriage Return (Enter).
    JE FIM_LEITURA          ; Se for Enter, finaliza a leitura.

    ; Converte o caractere para seu valor binário.
    SUB AL, '0'             ; Converte o caractere ASCII ('0' ou '1') para o valor numérico (0 ou 1).

    ; Prepara AX para a operação OR, garantindo que AH esteja zerado.
    MOV AH, 0               

    ; Desloca BX 1 casa para a esquerda para abrir espaço para o novo bit.
    SHL BX, 1

    ; Insere o valor binário lido no LSB de BX.
    OR BX, AX               ; Insere o novo bit (0 ou 1) na posição menos significativa de BX.

    LOOP LE_CARACTERE       ; Decrementa CX e repete o loop até CX ser 0 ou Enter ser pressionado.


FIM_LEITURA:
    ; Finaliza o programa.
    MOV AH, 4Ch
    INT 21h
MAIN ENDP
END MAIN