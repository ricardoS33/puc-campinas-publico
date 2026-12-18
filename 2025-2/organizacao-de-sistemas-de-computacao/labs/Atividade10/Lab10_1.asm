TITLE HEXOUBINOUDEC              ; Define o título do programa
.MODEL SMALL                ; Define o modelo de memória (pequeno)
.STACK 100h                 ; Reserva de pilha

.DATA
    MSG1   DB 'Voce vai querer digitar um binario (0), hexadecimal (1) ou decimal (2)? $'                ; mensagens salvas no .DATA
    MSG11  DB 10,13,'Voce vai querer que a saida seja binaria (0), hexadecimal (1) ou decimal (2)? $'  
    MSG2   DB 10,13,'Digite o valor: $'   
    MSG3   DB 10,13,'O valor convertido eh: $' 

.CODE
MAIN PROC
    MOV AX,@DATA            ; inicializa o segmento de dados
    MOV DS,AX

    ; ==========================
    ; Escolha do tipo de entrada
    MOV AH,9                ; função 09h: exibir string
    MOV DX,OFFSET MSG1
    INT 21h                 ; mostra a primeira mensagem

    MOV AH,1                ; função 01h: ler caractere
    INT 21h
    SUB AL,'0'              ; converte ASCII → número
    MOV BL,AL               ; guarda a escolha em BL (0,1,2)

    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21h                 ; pede o número ao usuário

    CMP BL,0
    JE LE_BINARIO           ; se 0, lê binário
    CMP BL,1
    JE LE_HEXA              ; se 1, lê hexadecimal
    CMP BL,2
    JE LE_DECIMAL           ; se 2, lê decimal

    JMP ESCOLHE_SAIDA       ; caso contrário, vai escolher saída

LE_BINARIO:
    CALL READB              ; chama rotina de leitura binária
    JMP ESCOLHE_SAIDA

LE_HEXA:
    CALL READH              ; chama rotina de leitura hexadecimal
    JMP ESCOLHE_SAIDA

LE_DECIMAL:
    CALL READDEC            ; chama rotina de leitura decimal
    JMP ESCOLHE_SAIDA

ESCOLHE_SAIDA:
    PUSH BX                 ; salva o número lido

    MOV AH,9
    MOV DX,OFFSET MSG11
    INT 21h                 ; pergunta o formato de saída

    MOV AH,1
    INT 21h
    SUB AL,'0'
    MOV CH,AL               ; armazena escolha de saída em CH

    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21h                 ; mostra "O valor convertido eh:"

    POP BX                  ; restaura BX com o número original

    CMP CH,0
    JE IMPRIME_BINARIO      ; saída binária
    CMP CH,1
    JE IMPRIME_HEXA         ; saída hexadecimal
    CMP CH,2
    JE IMPRIME_DECIMAL      ; saída decimal
    JMP FIM_PROGRAMA

IMPRIME_BINARIO:
    CALL PRINTB             ; imprime BX em binário
    JMP FIM_PROGRAMA

IMPRIME_HEXA:
    CALL PRINTH             ; imprime BX em hexadecimal
    JMP FIM_PROGRAMA

IMPRIME_DECIMAL:
    CALL PRINTDEC           ; imprime BX em decimal
    JMP FIM_PROGRAMA

FIM_PROGRAMA:
    MOV AH,4Ch              ; função 4Ch: encerra o programa
    INT 21h
MAIN ENDP

; ==========================
; Lê número DECIMAL
READDEC PROC
    XOR BX, BX          ; zera acumulador
LER_DEC:
    MOV AH, 1
    INT 21h             ; lê caractere
    CMP AL, 0Dh
    JE  FIM_READDEC     ; Enter termina leitura

    SUB AL, '0'         ; converte ASCII -> número
    MOV AH, 0
    MOV CX, AX          ; CX = valor do dígito

    MOV AX, BX
    MOV DX, 0
    MOV SI, 10
    MUL SI              ; AX = BX * 10
    ADD AX, CX          ; soma novo dígito
    MOV BX, AX          ; atualiza acumulador
    JMP LER_DEC
FIM_READDEC:
    RET
READDEC ENDP


; ==========================
; Lê número BINÁRIO
READB PROC
    XOR BX,BX               ; zera BX
    MOV CX,16               ; lê até 16 bits
PEDIR:
    MOV AH,1
    INT 21h
    CMP AL,0Dh
    JE FIM_READB             ; Enter encerra
    AND AL,0Fh
    SHL BX,1                 ; desloca BX à esquerda
    OR  BL,AL                ; adiciona bit lido
    LOOP PEDIR
FIM_READB:
    RET
READB ENDP

; ==========================
; Lê número HEXADECIMAL
READH PROC
    XOR BX,BX
    MOV CX,4                ; máximo de 4 dígitos (16 bits)
INICIO:
    MOV AH,1
    INT 21h
    CMP AL,0Dh
    JE FIM_READH             ; Enter encerra

    CMP AL,'9'
    JG LETRA                 ; se for letra (A–F)
    AND AL,0Fh               ; converte '0'–'9'
    JMP ROTACIONA
LETRA:
    SUB AL,37h               ; converte 'A'–'F' → 10–15
ROTACIONA:
    MOV AH,0
    SHL BX,4                 ; desloca 4 bits (1 nibble)
    OR  BX,AX                ; adiciona novo nibble
    DEC CX
    JNZ INICIO               ; repete até acabar
FIM_READH:
    RET
READH ENDP

; ==========================
; Imprime BX em BINÁRIO
PRINTB PROC
    MOV CX,16
PARTE1:
    ROL BX,1                 ; gira bit mais alto para carry
    JNC PARTE2
    MOV DL,'1'               ; se carry=1, imprime '1'
    JMP PARTE3
PARTE2:
    MOV DL,'0'               ; senão, imprime '0'
PARTE3:
    MOV AH,2
    INT 21h
    LOOP PARTE1              ; repete 16 vezes
    RET
PRINTB ENDP

; ==========================
; Imprime BX em HEXADECIMAL
PRINTH PROC
    MOV CX,4                 ; 4 dígitos hex
PRINTH_LOOP:
    PUSH BX
    MOV DL, BH
    SHR DL,4                 ; pega nibble alto
    ADD DL,'0'
    CMP DL,'9'
    JLE PRINTH_IMPRIME
    ADD DL,7                 ; ajusta para letras A–F
PRINTH_IMPRIME:
    MOV AH,2
    INT 21h
    POP BX
    SHL BX,4                 ; desloca 4 bits para a esquerda
    LOOP PRINTH_LOOP
    RET
PRINTH ENDP

; ==========================
; Imprime BX em DECIMAL
PRINTDEC PROC
    PUSH BX                  ; salva BX original
    MOV AX,BX
    MOV BX,10
    XOR CX,CX                ; zera contador

DIV_LOOP:
    XOR DX,DX
    DIV BX                   ; divide AX por 10
    PUSH DX                  ; guarda o dígito (resto)
    INC CX
    CMP AX,0
    JNE DIV_LOOP             ; continua enquanto quociente ≠ 0

PRINT_LOOP:
    POP DX
    OR DL,30h                ; converte número em ASCII
    MOV AH,2
    INT 21h                  ; imprime dígito
    LOOP PRINT_LOOP

    POP BX                   ; restaura BX
    RET
PRINTDEC ENDP

END MAIN
