TITLE LETRAS
.MODEL SMALL
.STACK 100h
.CODE
MAIN PROC

    MOV DL, 'a' 
    MOV AH, 02h ; Função para exibir um caractere em DL
 inicio:
          MOV CX, 4 ; Define o contador do loop em 4, para decrementar depois de cada caractere
    
          imprimirminusc:
               INT 21h ; Exibe o caractere atual em DL
               CMP DL, 'z' 
               JE maiusc ; Se o caractere for 'z', pula para imprimir maiúsculas
               INC DL ; Incrementa para o próximo caractere
               DEC CL ; Decrementa o contador do loop
               JNE imprimirminusc ; Se o contador não for zero, continua o loop


    ; Bloco executado após cada linha de 4 caracteres
    MOV DH, DL ; Salva o caractere atual
    MOV DL, 10 ; Carrega o caractere de nova linha
    INT 21h ; Imprime a nova linha
    MOV DL, DH ; Restaura o caractere original em DL
    JMP inicio ; Volta ao início para imprimir a próxima linha
    
    maiusc:
       MOV DH, DL ; Salva o último caractere ('z')
       MOV DL, 10 
       INT 21h 
       MOV DL, DH ; Restaura DL
       MOV DL, 'A' ; Começa com 'A' para as maiúsculas
       MOV AH, 02h ; Garante que AH está com a função de saída de caractere
    
     inicio2:
          MOV CX, 4 ; Define o contador do loop para imprimir 4 caracteres por linha
         imprimirmaiusc:
                     INT 21h ; Exibe o caractere atual em DL
                   CMP DL, 'Z'
                   JE fim ; Se o caractere for 'Z', pula para o final
                    INC DL 
                    DEC CL 
                   JNE imprimirmaiusc ; Se o contador não for zero, continua o loop

          ; Bloco executado após cada linha de 4 caracteres
         MOV DH, DL ; Salva o caractere atual
         MOV DL, 10 
         INT 21h 
         MOV DL, DH ; Restaura o caractere original em DL
         JMP inicio2 ; Volta ao início para imprimir a próxima linha

    
      fim:
        MOV AH, 4CH ; Código para a função de término do programa do DOS
        INT 21H 

 MAIN ENDP
END MAIN