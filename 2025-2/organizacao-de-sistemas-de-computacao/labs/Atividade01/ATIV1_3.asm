TITLE Eco2 ;Nome do programa
.MODEL SMALL ;Definição do modelo de memória
.DATA ;Marcação das variáveis
    MSG1 DB "Digite qualquer caractere: $"
    MSG2 DB 10,13,"O caractere digitado foi: $"
.CODE ;Início do executável
MAIN PROC ; Começo da função principal

    ; Acesso ao DATA
    MOV AX,@DATA
    MOV DS,AX

    ; Exibe MSG1
    MOV AH,9
    LEA DX,MSG1
    INT 21h

    ; Lê caractere e salva
    MOV AH,1
    INT 21h
    MOV BL,AL

    ; Pula linha 
    MOV AH,2
    MOV DL,10
    INT 21h

    ; Exibe MSG2
    MOV AH,9
    LEA DX,MSG2
    INT 21h

    ; Exibe caractere lido
    MOV AH,2
    MOV DL,BL
    INT 21h

    ; Acaba o programa
    MOV AH,4Ch
    INT 21h
 MAIN ENDP
END MAIN
