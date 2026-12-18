PUSH_ALL MACRO
    ; Salva vários registradores na pilha para preservar o estado
    PUSH AX          ; salva AX
    PUSH BX          ; salva BX 
    PUSH CX          ; salva CX 
    PUSH DX          ; salva DX
ENDM


POP_ALL MACRO
    ; Restaura os registradores salvos por PUSH_ALL (ordem inversa)
    POP DX           ; restaura DX
    POP CX           ; restaura CX
    POP BX           ; restaura BX
    POP AX           ; restaura AX
ENDM

MARCACAOUSUARIO_COLUNA MACRO
    ; Imprime numeração e setas das colunas (1,2,3) visualmente
    PUSH AX
    PUSH DX
    MOV AH,2         ; Preparação para função de char único (se necessário)

    MOV AH,9         ; Função DOS 09h: Imprimir string
    MOV DX, OFFSET MOSTRANDOCOLUNA
    INT 21H          ; imprime setas abaixo das colunas

    POP DX
    POP AX
ENDM

MARCACAOUSUARIO_LINHA MACRO 
    ;Imprime "->" e o número da linha à esquerda da matriz
    PUSH CX          ; protege CX (contador de linhas vindo do loop externo)
    PUSH_ALL
    ; Imprime "-> "
    
    MOV AH,9
    MOV DX, OFFSET ENFEITAR2
    INT 21H          ; imprime "->"

    MOV AH,2         ; Função DOS 02h: Imprimir caractere
    MOV BL,3
    SUB BL,CL        ; BL = 3 - CL (ajuste de índice visual pois o loop é decrescente)
    MOV DL,BL
    INC DL           ; vira 1..3 (ajusta base 0 para base 1)
    OR DL,30H        ; converte pra ASCII '1','2','3' (Adiciona 30h)
    INT 21H          ; imprime número da linha
    MOV DL,32        ; ASCII Espaço
    INT 21H
    INT 21H          ; dois espaços para formatação

    POP_ALL          ; restaura registradores (incluindo CX)
ENDM


PULA_LINHA MACRO
    ; Imprime quebra de linha (Line Feed - ASCII 10)
    PUSH AX
    PUSH DX
    MOV AH,2
    MOV DL,10 
    INT 21H          ; pula linha (LF)
    POP DX
    POP AX
ENDM


ESPACAMENTO MACRO
    LOCAL ESPACOS
    ; Imprime " | " com espaçamentos para a matriz ficar bonita
    PUSH_ALL
    MOV AH,2
    MOV CX,1             ; quantidade de blocos de espaço
    MOV DL,32            ; espaço antes do '|'
    INT 21H 
    MOV DL,'|'           ; imprime '|'
    INT 21H  
ESPACOS:                 ; rótulo do loop de espaços dentro do macro
    MOV DL,32            ; espaço depois do '|'
    INT 21H             
    LOOP ESPACOS
    POP_ALL
ENDM


CENTRALIZACAO MACRO
    LOCAL CENTRO
    ; Centraliza a matriz imprimindo espaços à esquerda da tela
    PUSH_ALL
    MOV CX,30            ; número de espaços para centralizar (margem esquerda)
CENTRO:                  ; rótulo do loop que imprime os espaços de centralização
    MOV AH,2
    MOV DL,32            ; Caractere espaço
    INT 21H
    LOOP CENTRO
    POP_ALL
ENDM
