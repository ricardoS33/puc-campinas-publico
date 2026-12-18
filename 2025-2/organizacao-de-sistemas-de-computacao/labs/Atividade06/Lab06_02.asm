TITLE REPEAT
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

    
REPEATTESTE:
        MOV AH,2
        MOV DL,' '        ; imprime espaço
        INT 21H

        MOV AH,2
        MOV DL,'*'        ; imprime asterisco
        INT 21H

        DEC CL            ; decrementa CL
        JNZ REPEATTESTE    ; se CL não zerou, repete, comparando no final do loop
    

    JMP COMECO            ; volta para pedir outro número

EXIT: 
    MOV AH,4Ch            ; encerra programa
    INT 21h

MAIN ENDP ; A princiapal diferença é que neste código o teste da condição é feito no final do loop REPEATTESTE (DEC CL e JNZ REPEATTESTE)
END MAIN  ; garantindo que o bloco de código seja executado pelo menos uma vez, igual o Do_While em C, 
          ; já no outro código (Lab_06_01.ASM) o teste é feito no início do loop (CMP CL,0 JE FIM_WHILE) similar ao While em C. 
