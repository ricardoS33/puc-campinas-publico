TITLE MAIORMENOR
.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 10,13,'Digite um numero (DISTINTOS): $'
    MSG2 DB 10,13,'O maior numero digitado eh: $'
    MSG3 DB 10,13,'O menor numero digitado eh: $'
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX                 ; inicializa segmento de dados

DIGITE:
    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H                   ; imprime pedido para o usuário

    MOV AH,1
    INT 21H
    MOV BL,AL                 ; BL = 1º número

    MOV AH,1
    INT 21H                   ; lê 2º número
    MOV CL,AL                 ; CL = 2º número

    CMP BL,AL
    JA PRINTARMAIORBL         ; se BL > AL, BL já é maior
    JMP TROCA                 ; senão troca para BL se tornar o maior

TROCA:
    MOV BH,BL                 ; salva BL
    MOV BL,CL                 ; BL vira maior
    MOV CL,BH                 ; CL vira menor
    JMP PRINTARMAIORBL

PRINTARMAIORBL:
    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21H                   ; imprime MS2

    MOV AH,2
    MOV DL,BL
    INT 21H                   ; mostra maior

PRINTARMENORAL:
    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21H                   ; imprime MSG3

    MOV AH,2
    MOV DL,CL
    INT 21H                   ; mostra menor

FIM:
    MOV AH,4CH
    INT 21H                   ; encerra
MAIN ENDP
END MAIN
