TITLE caractere
.MODEL SMALL
.STACK 100h ;memória usada para armazenar dados temporário, 100h = 256 bytes mas não estamos usando ainda
.DATA
    SAI DB 10,13,10,13,"Digite ESC para encerrar!$"
    MSG DB 10,13,"Digite qualquer caractere: $"
    DESC DB 10,13,"Esse caractere e um desconhecido.$"
    NUM DB 10,13,"Esse caractere e um numero$."
    LETMIN DB 10,13,"Esse caractere e uma letra minuscula$."
    LETMAI DB 10,13,"Esse caractere e uma letra maiuscula$"
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX
    ; Rótulo para o início do programa para qualquer diferente de ESC
    INICIO:
     ; Printa SAI
     MOV AH,9
     MOV DX,OFFSET SAI 
     INT 21h

     ; Printa MSG
     MOV AH,9
     MOV DX,OFFSET MSG 
     INT 21h

     ; Lê e salva o caractere lido em AL
     MOV AH,1
     INT 21h 
     MOV BL,AL

     ; ESC para encerrar o programa
     CMP BL,27
     JE FIM

     ; NUMERO ('0'–'9')
     CMP BL,48
     JB EDESCONHECIDO ; menor que '0' é desconhecido
     CMP BL,57
     JBE ENUMERO ; entre '0' e '9' é número

     ; LETRA MAIÚSCULA ('A'–'Z')
     CMP BL,65
     JB EDESCONHECIDO ; menor que 'A' é desconhecido
     CMP BL,90
     JBE ELETRAMAI ; entre 'A' e 'Z' é letra

     ; LETRA MINÚSCULA ('a'–'z')
     CMP BL,97
     JB EDESCONHECIDO ; menor que 'a' é desconhecido
     CMP BL,122
     JBE ELETRAMIN ; entre 'a' e 'z' é letra 

     ; Rótulo para caracteres desconhecidos
     EDESCONHECIDO:
        MOV AH,9
        MOV DX,OFFSET DESC ;printa DESC
        INT 21h
        JMP INICIO

     ; Rótulo para letras minúsculas
     ELETRAMIN:
        MOV AH,9
        MOV DX,OFFSET LETMIN ;printa LET
        INT 21h
        JMP INICIO

     ; Rótulo para letras maiúsculas
     ELETRAMAI:
        MOV AH,9
        MOV DX, OFFSET LETMAI
        INT 21h
        JMP INICIO

     ; Rótulo para números
     ENUMERO:
        MOV AH,9
        MOV DX,OFFSET NUM ;printa NUM
        INT 21h
        JMP INICIO
     ;Rótulo para finalizar o programa com o ESC
    FIM:
        MOV AH,4Ch
        INT 21h

MAIN ENDP
END MAIN