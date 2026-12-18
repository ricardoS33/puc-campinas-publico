TITLE ASTERISCOS2
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC
 MOV CX,50 ;contador para 50 vezes

    imprimir:
     MOV AH,02H ; Função para exibir um caractere em DL
     MOV DL,'*'
     INT 21h ;imprime '*'

     MOV AH,2 ;Pula linha, caso excluir a linha 12 até a 14, imprime todos * em uma linha só
     MOV DL,10 
     INT 21h

     LOOP imprimir ;loop com contador em CX

 MOV AH, 4CH
 INT 21H         
 MAIN ENDP
END MAIN