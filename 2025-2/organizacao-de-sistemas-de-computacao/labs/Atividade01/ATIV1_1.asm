TITLE Mensagens
.MODEL SMALL
.DATA
    MSG1 DB "Mensagem 1.$"
    MSG2 DB 10,13,"Mensagem 2.$"
.CODE
MAIN PROC
    ;Acessar o data
    MOV AX,@DATA 
    MOV DS,AX

    ;Exibe a MSG2
    MOV AH,9
    LEA DX,MSG1
    INT 21h

    ;Exibe MSG2
    MOV AH,9
    LEA DX,MSG2
    INT 21h

    ;Acaba o programa
    MOV AH,4Ch
    INT 21h
    
 MAIN ENDP
END MAIN