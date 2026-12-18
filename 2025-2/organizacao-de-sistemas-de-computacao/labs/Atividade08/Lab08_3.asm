TITLE LERHEX
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC
    MOV AX, @DATA           ; Carrega o segmento de dados
    MOV DS, AX
    
    XOR BX, BX              ; Zera o registrador BX, que acumulará o resultado final.
    MOV CX, 4               ; Define o contador para um máximo de 4 dígitos hexadecimais.

; --- Início do Loop Principal de Leitura 
READ_LOOP:
    MOV AH, 01h             ; Prepara para ler um único caractere do teclado.
    INT 21h                 ; Caractere lido é retornado em AL.

    CMP AL, 0Dh             ; 0Dh é o código ASCII para a tecla Enter.
    JE FIM                   ; Se for Enter, o número está completo, então sai do programa.

    CMP AL, '9'             ; Compara o código ASCII com o do caractere '9'.
    JG CONVERTER_LETRA       ; Se for maior, significa que é uma letra ('A'-'F').

CONVERT_DIGIT:
    ; Se chegou aqui, é um dígito de '0' a '9'.
    AND AL, 0Fh             ; Remove os 4 bits superiores do código ASCII 
    JMP MONTAR_NUMBER        ; Pula para a etapa de montagem do número.

CONVERTER_LETRA:
    ; Se chegou aqui, é uma letra de 'A' a 'F'.
    SUB AL, 37h             ; Converte o ASCII da letra para seu valor.

; --- Lógica para Montar o Número Final em BX 
MONTAR_NUMBER:
    MOV AH, 0               ; Limpa a parte alta de AX para garantir que apenas AL seja usado.
    
    ; Abre espaço para o novo dígito.
    SHL BX, 4               ; Desloca o conteúdo atual de BX 4 bits para a esquerda.
                            ; Ex: Se BX=1A, vira 1A0.

    ; Insere o novo dígito no espaço criado.
    OR BX, AX               ; Combina o valor do novo dígito (em AX) com BX.
                            ; Ex: Se o novo dígito é C, 1A0 OR C = 1AC.

    ; --- Controle do Loop ---
    DEC CX                  ; Decrementa o contador de dígitos.
    JNZ READ_LOOP           ; Se o contador (CX) não for zero, volta para ler o próximo dígito.

; --- Finalização do Programa 
FIM:
    MOV AH, 4Ch             ; Código para encerrar o programa.
    INT 21h                 
MAIN ENDP
END MAIN