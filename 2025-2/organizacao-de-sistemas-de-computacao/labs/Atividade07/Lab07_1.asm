TITLE DIVISAO
.MODEL SMALL
.STACK 100H

.DATA
    MSG1 DB 10,13,'Digite o Dividendo: $' 
    MSG2 DB 10,13,'Digite o Divisor: $'   ; Mensagens para orientação da execução
    MSG3 DB 10,13,'Quociente: $'        
    MSG4 DB 10,13,'Resto: $'             

.CODE
MAIN PROC
    XOR CX,CX           ; Zera CX (e CL junto), será usado para contar o quociente
    MOV AX,@DATA        ; Acessar o @DATA
    MOV DS,AX           

    MOV AH,9
    MOV DX,OFFSET MSG1  
    INT 21H             ; Imprime a mensagem "Digite o Dividendo:"

    MOV AH,1
    INT 21H             ; Lê um caractere do teclado 
    SUB AL,'0'          ; Converte de ASCII para número (ex: '5' -> 5)
    MOV BL,AL           ; Armazena o dividendo em BL

    MOV AH,9
    MOV DX,OFFSET MSG2  ; Mensagem "Digite o Divisor:"
    INT 21H

    MOV AH,1
    INT 21H             ; Lê o divisor
    SUB AL,'0'          ; Converte para número

DIVISAOLOOP:
    SUB BL,AL           ; Subtrai divisor do dividendo 
    INC CL              ; Incrementa CL (quociente)
    CMP BL,AL           ; Compara o resto parcial com o divisor
    JB RESULTADO        ; Se BL < divisor, acabou o loop
    JMP DIVISAOLOOP         ; Repetição do loop

RESULTADO:
    ADD CL,'0'          ; Converte o quociente para  o número em si na ASCII
    ADD BL,'0'          ; Converte o resto para o número em si na ASCII

    MOV AH,9
    MOV DL,OFFSET MSG3  ; Mensagem "Quociente:"
    INT 21H

    MOV AH,2
    MOV DL,CL           ; DL recebe o quociente convertido
    INT 21H             ; Imprime o quociente

    MOV AH,9
    MOV DL,OFFSET MSG4  ; Mensagem "Resto:"
    INT 21H

    MOV AH,2
    MOV DL,BL           ; DL recebe o resto convertido
    INT 21H             ; Imprime o resto

    MOV AH,4CH          ; Finaliza o programa
    INT 21H

MAIN ENDP
END MAIN
