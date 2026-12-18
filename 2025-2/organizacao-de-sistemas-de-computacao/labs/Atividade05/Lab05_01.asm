TITLE ASTERISCOS1
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC
 MOV CX,50 ;contador para 50 vezes

   imprimir:
    MOV AH,02H
    MOV DL,'*' ;imprime '*'
    INT 21h
    

    MOV AH,2 ;Pula linha, caso excluir a linha 12 até a 14, imprime todos '*' em uma linha só
    MOV DL,10
    INT 21h
   
    DEC CX ;decrementa o contador
    JNZ imprimir

 MOV AH, 4CH ;finaliza o programa
 INT 21H         
 MAIN ENDP

END MAIN