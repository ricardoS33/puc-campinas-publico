TITLE SOMAMATRIZ
.MODEL SMALL
.STACK 100h

PULA_LINHA MACRO
    MOV AH,2
    MOV DL,10
    INT 21h
ENDM

.DATA
    MSG1 DB 'Digite a primeira matriz: $'
    MSG2 DB 10,13,'Digite a segunda matriz: $'
    MSG3 DB 10,13,'A MATRIZ-SOMA EH: $'
    N    EQU 3

    MATRIZ1     DB N DUP (N DUP(?))
    MATRIZ2     DB N DUP (N DUP(?))
    MATRIZ_SOMA DB N DUP (N DUP(?))

.CODE 
MAIN PROC
; PROGRAMA PRINCIPAL
; ENTRADA: usuário fornece duas matrizes 3x3
; SAÍDA : matriz soma impressa na tela
    MOV AX,@DATA
    MOV DS,AX

    CALL LER1
    CALL LER2
    PULA_LINHA

    CALL PRINT1
    PULA_LINHA
    MOV DL,'+'
    INT 21h
    PULA_LINHA
    CALL PRINT2

    CALL SOMANDO
    CALL PRINTSOMA

    MOV AH,4Ch
    INT 21h
MAIN ENDP

LER1 PROC
; LÊ A MATRIZ1 (3x3) DO TECLADO
; ENTRADA: nenhuma (usa endereço fixo MATRIZ1)
; SAÍDA : MATRIZ1 preenchida

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV AH,9
    MOV DX, OFFSET MSG1
    INT 21h
    PULA_LINHA

    MOV CX, N
    XOR BX,BX

LERLINHA1:
    PUSH CX
    MOV CX, N
    XOR SI,SI

LERCOLUNA1:
    MOV AH,1
    INT 21h
    MOV MATRIZ1[BX][SI], AL
    INC SI
    LOOP LERCOLUNA1

    INC BX
    POP CX
    LOOP LERLINHA1

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
LER1 ENDP


LER2 PROC
; LÊ A MATRIZ2 (3x3) DO TECLADO
; ENTRADA: nenhuma (usa endereço fixo MATRIZ2)
; SAÍDA : MATRIZ2 preenchida

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV AH,9
    MOV DX, OFFSET MSG2
    INT 21h
    PULA_LINHA

    MOV CX, N
    XOR BX,BX

LERLINHA2:
    PUSH CX
    MOV CX, N
    XOR SI,SI

LERCOLUNA2:
    MOV AH,1
    INT 21h
    MOV MATRIZ2[BX][SI], AL
    INC SI
    LOOP LERCOLUNA2

    INC BX
    POP CX
    LOOP LERLINHA2

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
LER2 ENDP

SOMANDO PROC
; SOMA ELEMENTO A ELEMENTO DE MATRIZ1 E MATRIZ2
; ENTRADA: Matrizes 1 e 2 preenchidas
; SAÍDA : MATRIZ_SOMA com os valores somados (0..18)
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, N
    XOR BX,BX

LERLINHASOMA:
    PUSH CX
    MOV CX, N
    XOR SI,SI

LERCOLUNASOMA:
    MOV DL, MATRIZ1[BX][SI]
    AND DL,0Fh

    MOV DH, MATRIZ2[BX][SI]
    AND DH,0Fh

    ADD DL, DH
    MOV MATRIZ_SOMA[BX][SI], DL

    INC SI
    LOOP LERCOLUNASOMA

    INC BX
    POP CX
    LOOP LERLINHASOMA

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
SOMANDO ENDP


PRINT1 PROC
; IMPRIME A MATRIZ1 (VALORES EM ASCII)
; ENTRADA: MATRIZ1 preenchida
; SAÍDA : matriz exibida linha por linha

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    PULA_LINHA

    MOV CX,N
    XOR BX,BX

LERLINHALOOP1:
    PUSH CX
    MOV CX,N
    XOR SI,SI

LERCOLUNALOOP1:
    MOV DL, MATRIZ1[BX][SI]
    MOV AH,2
    INT 21h

    INC SI
    LOOP LERCOLUNALOOP1

    PULA_LINHA
    INC BX
    POP CX
    LOOP LERLINHALOOP1

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT1 ENDP



PRINT2 PROC
; IMPRIME A MATRIZ2 (VALORES EM ASCII)
; ENTRADA: MATRIZ2 preenchida
; SAÍDA : matriz exibida linha por linha
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    PULA_LINHA

    MOV CX,N
    XOR BX,BX

LERLINHALOOP2:
    PUSH CX
    MOV CX,N
    XOR SI,SI

LERCOLUNALOOP2:
    MOV DL, MATRIZ2[BX][SI]
    MOV AH,2
    INT 21h

    INC SI
    LOOP LERCOLUNALOOP2

    PULA_LINHA
    INC BX
    POP CX
    LOOP LERLINHALOOP2

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT2 ENDP


PRINTSOMA PROC
; IMPRIME A MATRIZ_SOMA (CONVERTENDO 0..9 PARA ASCII)
; ENTRADA: MATRIZ_SOMA preenchida
; SAÍDA : matriz soma impressa linha por linha
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV AH,9
    MOV DX, OFFSET MSG3
    INT 21h
    PULA_LINHA

    MOV CX,N
    XOR BX,BX

LERLINHA3:
    PUSH CX
    MOV CX,N
    XOR SI,SI

LERCOLUNA3:
    MOV DL, MATRIZ_SOMA[BX][SI]
    OR  DL,30h
    MOV AH,2
    INT 21h

    INC SI
    LOOP LERCOLUNA3

    PULA_LINHA
    INC BX
    POP CX
    LOOP LERLINHA3

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINTSOMA ENDP

END MAIN
