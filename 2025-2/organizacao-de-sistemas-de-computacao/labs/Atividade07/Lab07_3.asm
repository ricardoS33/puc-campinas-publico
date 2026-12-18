TITLE PARIMPAR
.MODEL SMALL              
.STACK 100H               
.DATA
    MSG1 DB 10,13,'Digite o numero que sera analisado: $' ; Mensagem de entrada
    MSG2 DB 10,13,'Eh impar: $'                          
    MSG3 DB 10,13,'Eh par: $'                           
.CODE
MAIN PROC
    MOV AX,@DATA           ; Carrega o segmento de dado
    MOV DS,AX              ; Acessar o @DATA

    MOV CX,2               ; Define quantidade de repetições para loop ler

    LER:
    MOV AH,9               
    MOV DX,OFFSET MSG1     
    INT 21H                ; Exibe a mensagem 1

    MOV AH,1              
    INT 21H                
    AND AL,0FH             ; Converte ASCII para número
    MOV BL,AL              ; Guarda valor em BL

    TEST AL,01H            ; Verifica bit menos significativo
    JNZ IMPAR              ; Se = 1, é ímpar

    ADD BL,'0'             ; Converte número para ASCII
    MOV AH,9               
    MOV DX,OFFSET MSG3     
    INT 21H                ; Exibe MSG3

    MOV AH,2               ; Função para imprimir caractere
    MOV DL,BL              ; Carrega número convertido
    INT 21H                ; Mostra o dígito

    LOOP LER               ; Decrementa CX e volta ao rótulo
    JMP FIM                ; Salta para o fim

    LOOP LER               ; (Essa linha nunca será executada)

    IMPAR:
    ADD BL,'0'             ; Converte número para ASCII
    MOV AH,9               
    MOV DX,OFFSET MSG2     
    INT 21H                ; Exibe MSG2
           
    MOV AH,2               ; Função para exibir caractere
    MOV DL,BL              ; Carrega número convertido
    INT 21H                ; Mostra o dígito
    LOOP LER               ; Volta para a leitura

    FIM:
    MOV AH,4CH             ; Função para encerrar programa
    INT 21H                

MAIN ENDP
END MAIN
