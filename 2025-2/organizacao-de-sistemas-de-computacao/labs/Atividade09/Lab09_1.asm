TITLE INVERTE_VETOR
.MODEL SMALL
.STACK 100H

.DATA
    MSG1 DB 10,13,'Digite o Vetor (7 numeros): $' 
    MSG2 DB 10,13,'Vetor: $'
    VETOR DB 0,0,0,0,0,0,0      ; Reserva espaço para 7 números

.CODE
MAIN PROC
    XOR BX,BX         ; Zera BX (índice do vetor)
    MOV AX,@DATA
    MOV DS,AX              ; Inicializa segmento de dados


    CALL LEVETOR
    CALL IMPRIME_VETOR
    CALL INVERTE_VETOR
    CALL IMPRIME_VETOR

    MOV AH,4CH
    INT 21H                ; Fim do programa
   
MAIN ENDP


LEVETOR PROC
    MOV CX,7               ; Número de elementos no vetor

    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H                ; Exibe MSG1

    LENDO:
    MOV AH,1
    INT 21H                ; Lê um número
    AND AL,0Fh             ; Converte ASCII -> número

    MOV VETOR[BX],AL      ; Armazena no vetor
    INC BX                 ; Incrementa índice do vetor
    LOOP LENDO         ; Repete até ler 7 números

    RET 
LEVETOR ENDP

IMPRIME_VETOR PROC
    XOR BX,BX              ; Zera BX (índice do vetor)
    XOR AX,AX              ; Zera AX
    MOV CX,7               ; Número de elementos no vetor

    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21H                ; Exibe MSG2

    IMPRIMINDO:
    MOV AL,VETOR[BX]      ; Carrega o elemento do vetor
    ADD AL,'0'             ; Converte p/ ASCII

    MOV DL,AL
    MOV AH,2
    INT 21H                ; Exibe o número

    INC BX                 ; Incrementa índice do vetor
    LOOP IMPRIMINDO       ; Repete até imprimir 7 números

    RET
IMPRIME_VETOR ENDP

INVERTE_VETOR PROC
    XOR BX,BX              ; Zera BX (índice do vetor)
    XOR AX,AX              ; Zera AX
    MOV SI,0               ; Índice inicial
    MOV DI,6               ; Índice final (7-1)

    INVERTENDO:
    CMP SI,DI              ; Compara os índices
    JE FIM_INVERTE       ; Se SI = DI, termina a inversão

    ; Troca VETOR[SI] com VETOR[DI]
    MOV AL,VETOR[SI]      ; Carrega o valor em SI
    MOV BL,VETOR[DI]      ; Carrega o valor em DI
    MOV VETOR[SI],BL      ; Armazena o valor de DI em SI
    MOV VETOR[DI],AL      ; Armazena o valor de SI em DI

    INC SI                 ; Incrementa o índice inicial
    DEC DI                 ; Decrementa o índice final
    JMP INVERTENDO         ; Repete o processo

FIM_INVERTE:
    RET
INVERTE_VETOR ENDP
END MAIN
