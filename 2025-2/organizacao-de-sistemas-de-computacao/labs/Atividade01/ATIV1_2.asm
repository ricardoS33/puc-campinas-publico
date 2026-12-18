TITLE Eco
.MODEL SMALL
.CODE
MAIN PROC
    ;Exibe o ponto de interrogação na tela
    MOV AH,2
    MOV DL,"?"
    INT 21h

    ;Guarda o caracter em AL
    MOV AH,1
    INT 21h

    ;Copia para o caracter de AL em BL
    MOV BL,AL

    ;Pula linha
    MOV AH,2
    MOV DL,10 ; O código ASC do caracter Line Feed é 10 (0Ah)
    INT 21h

    ;Exibe o carater lido
    MOV AH,2
    MOV DL,BL
    INT 21h

    ;Finaliza o programa
    MOV AH,4Ch
    INT 21h

 MAIN ENDP
END MAIN