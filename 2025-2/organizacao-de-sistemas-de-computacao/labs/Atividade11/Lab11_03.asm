TITLE LETRAMAIUSC_EM_MINUSC
.MODEL SMALL
.STACK 100h

.DATA
    MSG1 DB 'Digite a letra maiuscula: $'
    MSG2 DB 10,13,'Sua minuscula eh: $'
    TABELA DB 'a','b','c','d','e','f','g','h','i','j','k','l','m','n','o','p','q','r','s','t','u','v','w','x','y','z'

.CODE
MAIN PROC
; PROGRAMA PRINCIPAL
; ENTRADA: usuário digita uma letra maiúscula
; SAÍDA : impressão da letra correspondente em minúsculo
    MOV AX,@DATA
    MOV DS,AX

    MOV BX, OFFSET TABELA              ; tabela usada pelo XLAT

    MOV AH,9
    MOV DX, OFFSET MSG1
    INT 21h

    MOV AH,1
    INT 21h                            ; AL recebe a letra digitada

    CALL TRANSFORMACAO                 ; converte para minúscula

    MOV AH,4Ch
    INT 21h
MAIN ENDP



TRANSFORMACAO PROC
; CONVERTE UMA LETRA MAIÚSCULA EM MINÚSCULA USANDO XLAT
; ENTRADA: AL = letra maiúscula ('A'..'Z'), BX = tabela de minúsculas
; SAÍDA : letra minúscula impressa na tela
    MOV AH,0                            ; zera AH (boa prática)

    SUB AL,'A'                          ; mapeia 'A'..'Z' → 0..25

    XLAT                                ; AL recebe TABELA[AL]

    MOV CL,AL                           ; salva resultado

    MOV AH,9
    MOV DX, OFFSET MSG2
    INT 21h

    MOV AH,2
    MOV DL,CL                           ; DL = letra minúscula
    INT 21h                             ; imprime

    RET
TRANSFORMACAO ENDP

END MAIN
