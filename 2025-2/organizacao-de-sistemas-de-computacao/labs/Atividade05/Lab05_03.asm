TITLE LETRAS
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC

 MOV DL, 'a' 
 MOV AH, 02h ; Função para exibir um caractere em DL
 MOV CX, 26 ; Define o contador do loop em 26, para as letras do alfabeto
  minusc:
    INT 21H 
    INC DL

    CMP DL, 'z' ; ate chegar em z
    
    LOOP minusc ;loop com contador em CX

  MOV DL, 10
  INT 21H

  MOV DL, 'A'
  MOV AH, 02h ; Função para exibir um caractere em DL
  MOV CX, 26 ; Define o contador do loop em 26, para as letras do alfabeto
  maiusc:
    INT 21H 
    INC DL

    CMP DL, 'Z' ; ate chegar em Z
    
    LOOP maiusc ;loop com contador em CX


 MAIN ENDP
END MAIN