TITLE Exercicio 5 - Estilo .MODEL SMALL
.MODEL SMALL
.STACK 100h
.DATA
    ; --- Variaveis de entrada para o teste 
    NUMERO       DW 8     ; O numero a ser dividido (para AX)
    POTENCIA_VAL DB 2     ; A potencia de 2 (para CL), ou seja, 2^2 = 4

.CODE
MAIN PROC
    ; 1. Inicializa o segmento de dados (DS)
    MOV AX, @DATA
    MOV DS, AX

    MOV AX, NUMERO       ; Carrega 8 em AX
    MOV CL, POTENCIA_VAL ; Carrega 2 em CL

    CALL POTENCIA

   or al,30h
   mov dl,al ;printa se for menor que 9, para testar só
   mov ah,2
   INT 21h

    MOV AH, 4Ch          ; terminar o programa
    INT 21h
MAIN ENDP

POTENCIA PROC
;DIVIDE UM NUMERO PELA POTENCIA DE DOIS
;ENTRADA AX O NUMERO E CX A POTENCIA
;SAIDA AX O RESULTADO
 SHR AX,CL
 RET
POTENCIA ENDP 

END MAIN