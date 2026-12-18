TITLE SOMAMAT
.MODEL SMALL
.STACK 100h
.DATA
    MATRIZ4X4 DB 0,0,0,0
              DB 0,0,0,0
              DB 0,0,0,0
              DB 0,0,0,0 
    MSG1 DB 10,13,'Digitando os elementos da matriz 4x4 (ENTRE 0 E 6): $'
    MSG2 DB 10,13,'A soma dos elementos da matriz eh: $'
    PULA_LINHA DB 10,13,'$'

.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX              ; Inicializa segmento de dados

    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H                ; Exibe MSG1

    CALL LER_MATRIZ
    CALL PRINTARMATRIZ
    CALL SOMA_MATRIZ

    MOV AH,4CH
    INT 21H                ; Fim do programa
MAIN ENDP

LER_MATRIZ PROC
    XOR BX,BX          ; coluna = 0
    XOR SI,SI          ; linha = 0
    MOV CX,4           ; 4 linhas
LINHA_LOOP_LER:
    PUSH CX
    MOV CX,4           ; 4 colunas
COLUNA_LOOP_LER:
    MOV AH,1
    INT 21H                ; Lê um número

    CMP AL,'6'
    JA CARACTER_INVALIDO     ; Se > 6, lê novamente

    AND AL,0Fh             ; Converte ASCII -> número
    MOV MATRIZ4x4[BX][SI],AL

    INC SI
    LOOP COLUNA_LOOP_LER

    XOR SI,SI      ; volta coluna = 0
    ADD BX,4       ; próxima linha
    POP CX
    LOOP LINHA_LOOP_LER

    RET

    CARACTER_INVALIDO:
    CALL MAIN
LER_MATRIZ ENDP

PRINTARMATRIZ PROC
    XOR BX,BX          ; coluna = 0
    XOR SI,SI          ; linha = 0
    MOV CX,4           ; 4 linhas

    MOV AH,9
    MOV DX,OFFSET PULA_LINHA
    INT 21H                ; Pula 1 linha

LINHA_LOOP:
    PUSH CX
    MOV CX,4           ; 4 colunas

COLUNA_LOOP:
    MOV AL,MATRIZ4x4[BX][SI]
    OR AL,30h         ; Converte p/ ASCII

    MOV AH,2
    MOV DL,AL       ; Lê um caracter
    INT 21h

    INC SI
    LOOP COLUNA_LOOP

    
    MOV AH,9
    MOV DX,OFFSET PULA_LINHA    
    INT 21H        ; Pula linha

    XOR SI,SI      ; volta coluna = 0
    ADD BX,4       ; próxima linha
    POP CX
    LOOP LINHA_LOOP

    RET
PRINTARMATRIZ ENDP

SOMA_MATRIZ PROC
    XOR AX,AX           ; AX = acumulador (16 bits)
    XOR BX,BX           ; linha = 0
    XOR SI,SI           ; coluna = 0
    MOV CX,4            ; 4 linhas

LINHA_LOOP_SOMA:
    PUSH CX
    MOV CX,4            ; 4 colunas

COLUNA_LOOP_SOMA:
    MOV DL,MATRIZ4x4[BX][SI] ; lê elemento por elemento
    ADD AL,DL                 ; soma em AL (0–9)
    
    INC SI
    LOOP COLUNA_LOOP_SOMA
    
    XOR SI,SI          ; volta coluna = 0
    ADD BX,4           ; próxima linha

    POP CX

 LOOP LINHA_LOOP_SOMA
    PUSH AX           ;Guarda o valor de AX na pilha
    
    MOV AH,9
    MOV DX,OFFSET MSG2 ;exibe msg2
    INT 21H

    
    POP DX            ; pega aquilo que estava em AX antigo e coloca em DX
    MOV AH,0
    OR DL,30h         ; soma + '0' → caractere (OR DL,30h transforma em caractere e AND DL,0Fh transforma em numero)
  

    MOV AH,2
    INT 21H         ;printa oq ta em DL

    RET
SOMA_MATRIZ ENDP
END MAIN