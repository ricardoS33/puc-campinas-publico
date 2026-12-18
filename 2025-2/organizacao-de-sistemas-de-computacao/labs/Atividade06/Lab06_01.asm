TITLE WHILE
.MODEL SMALL
.STACK 100H
.DATA
    MSG1 DB 10,13,'Escolha um numero de 1 a 9 ou ENTER para sair: $'
.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX
    XOR CX,CX             ; zera CX

COMECO:
    MOV AH,9              ; mostra mensagem
    MOV DX, OFFSET MSG1
    INT 21H

    MOV AH,1              ; lê caractere
    INT 21H
    
    CMP AL,13             ; ENTER para sair
    JE EXIT

    SUB AL,'0'            ; transforma caractere em número
    MOV CL,AL             ; guarda em CL

    
WHILETESTE:
        CMP CL,0
        JE FIM_WHILE       ; se CL = 0, sai do loop, comparando no início do loop

        MOV AH,2
        MOV DL,' '         ; printa espaço
        INT 21H

        MOV AH,2
        MOV DL,'*'         ; printa asterisco
        INT 21H

        DEC CL             ; decrementa CL
        JMP WHILETESTE
FIM_WHILE:

    JMP COMECO             ; volta para pedir outro número

EXIT: 
    MOV AH,4Ch
    INT 21h

MAIN ENDP
END MAIN