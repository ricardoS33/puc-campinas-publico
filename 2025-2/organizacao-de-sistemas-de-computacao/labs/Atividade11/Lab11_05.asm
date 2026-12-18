TITLE Exercicio 5 - Estilo .MODEL SMALL
.MODEL SMALL
.STACK 100h
.DATA
    ; --- Variaveis de entrada para o teste 
    NUMERO       DW 2     ; O numero a ser multiplicado (para AX)
    POTENCIA_VAL DB 2     ; A potencia de 2 (para CL), ou seja, 2^2 = 4

.CODE
MAIN PROC
    ; 1. Inicializa o segmento de dados (DS)
    MOV AX, @DATA
    MOV DS, AX

    MOV AX, NUMERO       ; Carrega 2 em AX
    MOV CL, POTENCIA_VAL ; Carrega 2 em CL

    CALL POTENCIA

   or al,30h
   mov dl,al ;printa se for menor que 9, para testar só
   mov ah,2
   INT 21h

    MOV AH, 4Ch          ; terminar o programa
    INT 21h
MAIN ENDP

; --- Procedimento de Multiplicacao ---
; Este eh o procedimento que voce criou.
POTENCIA PROC 
    ;MULTIPLCA UM NUMERO PELA POTENCIA DE DOIS
    ;ENTRADA: AX O NUMERO E CL A POTENCIA
    ;SAIDA AX O RESULTADO
    
    SHL AX, CL
    
    ; Retorna para MAIN
    RET 
POTENCIA ENDP

END MAIN