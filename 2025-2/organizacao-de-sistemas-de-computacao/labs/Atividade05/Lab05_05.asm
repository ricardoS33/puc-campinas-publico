TITLE CARACTERE
.MODEL SMALL
.STACK 100h
.DATA
    MSG1 DB 10,13,"Digite o 1o numero: $"
    MSG2 DB 10,13,"Digite o 2o numero: $"
    MSG3 DB 10,13,"Digite o 3o numero: $"
    MSG4 DB 10,13,"Digite o 4o numero: $"
    MSG5 DB 10,13,"Digite o 5o numero: $"
    MSG6 DB 10,13,"A soma eh: $"
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX
    MOV BL,0        ; acumulador da soma inicializado em 0

    ; primeiro número
    MOV AH,9
    MOV DX,OFFSET MSG1 ;mostra mensagem na tela
    INT 21h
    MOV AH,1 ; lê caractere do teclado
    INT 21h
    ADD BL,AL       ; soma valor ASCII

    ; segundo número
    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21h
    MOV AH,1 
    INT 21h
    ADD BL,AL      

    ; terceiro número
    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21h
    MOV AH,1
    INT 21h
    ADD BL,AL

    ; quarto número
    MOV AH,9
    MOV DX,OFFSET MSG4
    INT 21h
    MOV AH,1
    INT 21h
    ADD BL,AL

    ; quinto número
    MOV AH,9
    MOV DX,OFFSET MSG5
    INT 21h
    MOV AH,1
    INT 21h
    ADD BL,AL

    
    SUB BL,240      ;converte soma ASCII para valor numérico (5 x '0' = 240)

    ; resultado
    MOV AH,9
    MOV DX,OFFSET MSG6
    INT 21h

    ADD BL,'0'      ; converte de volta para ASCII para printar
    MOV DL,BL
    MOV AH,2
    INT 21h

    ; fim
    MOV AH,4Ch
    INT 21h

MAIN ENDP
END MAIN
