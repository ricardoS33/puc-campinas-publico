TITLE IMPHEX
.MODEL SMALL
.STACK 100h
.DATA
    VALOR_HEX DW 0B1ACh ; Valor de exemplo para ser impresso.
.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV BX, VALOR_HEX       ; Carrega o valor de exemplo em BX.

    CALL PRINTH             ; Chama o procedimento para imprimir em hexadecimal.

    MOV AH, 4Ch             ; Função 4Ch -> encerra o programa.
    INT 21h
MAIN ENDP

; Imprime BX em hexadecimal (4 dígitos)
PRINTH PROC
    MOV CX, 4               ; Serão 4 iterações, uma para cada dígito.
PRINTH_LOOP:
        PUSH BX             ; Salva o valor atual de BX.
        PUSH CX            ; Salva o contador CX.

        ; Isola os 4 bits mais significativos para impressão.
        MOV DX, BX          ; Copia BX para DX para manipulação.
        MOV CL, 12          ; Prepara para deslocar 12 bits.
        SHR DX, CL          ; Desloca 12 bits para a direita (ex: B1AC -> 000B).
                            ; O dígito 'B' agora está em DL.
        
        ADD DL, '0'         ; Converte para o caractere ASCII 
        CMP DL, '9'         ; Verifica se o valor é maior que 9.
        JLE PRINTH_PUT      ; Se for um dígito, pula para a impressão.
        ADD DL, 7           ; Se for uma letra ('A'-'F'), corrige o valor ASCII.

PRINTH_PUT:
        MOV AH, 02h         ; Prepara para imprimir o caractere.
        INT 21h
        
        POP CX              ; Restaura o valor original de CX.
        POP BX              ; Restaura o valor original de BX.
        SHL BX, 4           ; Desloca BX 4 bits para a esquerda para preparar o próximo dígito.
    LOOP PRINTH_LOOP
    RET                     ; Retorna para quem chamou o procedimento.
PRINTH ENDP

END MAIN