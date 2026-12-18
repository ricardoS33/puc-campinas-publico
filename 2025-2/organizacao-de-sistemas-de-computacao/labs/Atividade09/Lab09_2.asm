TITLE PRINTARMATRIZ
.MODEL SMALL
.STACK 100H
.DATA
    MATRIZ4X4 DB 1,2,3,4
              DB 4,3,2,1
              DB 5,6,7,8
              DB 8,7,6,5 
    MSG1 DB 10,13,'Matriz 4x4 eh: $'
    PULA_LINHA DB 10,13,'$'
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX              ; Inicializa segmento de dados

    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H                ; Exibe MSG1

    MOV AH,9
    MOV DX,OFFSET PULA_LINHA
    INT 21H                ; Pula linha

    CALL PRINTARMATRIZ
    MOV AH,4CH
    INT 21H                ; Fim do programa
MAIN ENDP

PRINTARMATRIZ PROC
    XOR BX,BX          ; coluna = 0
    XOR SI,SI          ; linha = 0
    MOV CX,4           ; 4 linhas

LINHA_LOOP:
    PUSH CX
    MOV CX,4           ; 4 colunas

COLUNA_LOOP:
    MOV AL,MATRIZ4x4[BX][SI]
    OR AL,30h             ; Converte p/ ASCII

    
    MOV AH,2      ;Lê um caracter
    MOV DL,AL
    INT 21h

    INC SI
    LOOP COLUNA_LOOP

    ; quebra de linha
    MOV AH,9
    MOV DX,OFFSET PULA_LINHA    
    INT 21H                ; Pula linha

    XOR SI,SI      ; volta coluna = 0
    ADD BX,4       ; próxima linha
    POP CX
    LOOP LINHA_LOOP

    RET
PRINTARMATRIZ ENDP
END MAIN