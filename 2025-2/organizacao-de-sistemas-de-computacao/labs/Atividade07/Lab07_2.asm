TITLE MULTIPLICACAO
.MODEL SMALL
.STACK 100H

.DATA
    MSG1 DB 10,13,'Digite o Multiplicando: $' 
    MSG2 DB 10,13,'Digite o Multiplicador: $'
    MSG3 DB 10,13,'Resultado: $'

.CODE
MAIN PROC
    XOR CX,CX              ; Zera CX (usado como contador)
    MOV AX,@DATA
    MOV DS,AX              ; Inicializa segmento de dados

    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H                ; Exibe MSG1

    MOV AH,1
    INT 21H                ; Lê 1º número
    AND AL,0Fh             ; Converte ASCII -> número
    MOV BL,AL              ; Guarda multiplicando

    MOV AH,9
    MOV DX,OFFSET MSG2
    INT 21H                ; Exibe MSG2

    MOV AH,1
    INT 21H                ; Lê 2º número
    AND AL,0Fh
    MOV CH,BL              ; Guarda multiplicador

    MOV BL,0               ; AL será o resultado

MULTIPLICACAOLOOP:
    CMP CL,CH              ; Se contador = multiplicador, sai do loop
    JE RESULTADO          
    ADD BL,AL              ; Soma o multiplicando em BL
    INC CL                 ; Incrementa contador para comparar novamente depois
    JMP MULTIPLICACAOLOOP  ; mantém loop

RESULTADO:
    ADD BL,'0'             ; Converte p/ ASCII novamente, só para printar

    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21H                ; Exibe a MSG3

    MOV DL,BL
    MOV AH,2
    INT 21H                ; Exibe o resultado

    MOV AH,4CH
    INT 21H                ; Fim do programa
MAIN ENDP
END MAIN
