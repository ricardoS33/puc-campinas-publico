TITLE ESPELHA_BITS
.MODEL SMALL
.STACK 100h

.DATA
    NUM DB 01100100b
    MSG1 DB 10,13,'O numero a ser espelhado em binario eh: 01100100$'
    MSG2 DB 10,13,'O resultado eh: $'

.CODE

MAIN PROC
; PROGRAMA PRINCIPAL
; ENTRADA: nenhuma
; SAÍDA : imprime o número original e seu espelho em binário
    MOV AX,@DATA
    MOV DS,AX

    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21h

    MOV BL,NUM                ; BL contém o byte a ser espelhado

    CALL INVERTE              ; espelha bits de BL

    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21h

    MOV AL,BL                 ; carrega valor espelhado
    ADD AL,30h                ; não usado no PRINT, mas mantido
    MOV DL,AL

    CALL PRINT                ; imprime BL em binário

    MOV AH,4Ch
    INT 21h
MAIN ENDP


PRINT PROC
; IMPRIME O CONTEÚDO DE BL EM BINÁRIO (8 BITS)
; ENTRADA: BL = byte a ser impresso
; SAÍDA : imprime '0' e '1' representando todos os bits de BL
    PUSH AX
    PUSH CX
    PUSH DX

    MOV CX,8                 ; imprime 8 bits

PRINT_LOOP:
    SHL BL,1                 ; desloca bit p/ Carry
    JNC PRINT_ZERO           ; CF=0 → imprime '0'
    MOV DL,'1'
    JMP PRINT_geral

PRINT_ZERO:
    MOV DL,'0'               ; CF=0 → imprime 0

PRINT_geral:
    MOV AH,2
    INT 21h
    LOOP PRINT_LOOP

    POP DX
    POP CX
    POP AX
    RET
PRINT ENDP



INVERTE PROC
; ESPelha OS BITS DE BL
; ENTRADA: BL = byte original (8 bits)
; SAÍDA : BL contém os bits invertidos (espelhados)
    PUSH AX
    PUSH CX

    XOR AL,AL               ; zera acumulador do espelho

    MOV CL,1                ; desloca 1 bit por vez
    MOV CH,8                ; total de 8 bits

ESPELHA:
    SHL BL,CL               ; envia bit mais significativo para CF
    RCR AL,CL               ; injeta CF no bit 7, depois desce com RCR
    DEC CH
    JNZ ESPELHA

    MOV BL,AL               ; resultado final vai para BL

    POP CX
    POP AX
    RET
INVERTE ENDP

END MAIN
