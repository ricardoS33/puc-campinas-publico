title maiuscula          
.model small             
.data                    
    msg1 db 13,10,'Digite uma letra minuscula: $'
    msg2 db 13,10,'A letra maiuscula que corresponde e: $'
.code
main proc 

    ; Inicializa o segmento de dados (DS = @data)
    mov ax,@data
    mov ds,ax

    ; Exibe a mensagem inicial pedindo a letra
    mov ah,9           ; função 09h = imprime string até encontrar '$'
    lea dx,msg1        ; carrega o endereço da mensagem em DX
    int 21h            ; chamada do DOS para imprimir
    
    ; Lê uma letra do teclado
    mov ah,1           ; função 01h = leitura de 1 caractere
    int 21h            ; DOS lê do teclado → caractere vai para AL
    mov bl,al          ; guarda o caractere lido em BL (
    
    ; Exibe a mensagem "A letra maiuscula..."
    mov ah,9           ; função 09h = imprime string até '$'
    lea dx,msg2        ; carrega o endereço da mensagem
    int 21h            ; imprime na tela
    
    ; Converte e exibe a letra em maiúsculo
    mov ah,2           ; função 02h = imprimir 1 caractere
    mov dl,bl          ; recupera a letra digitada
    sub dl,32          ; converte minúscula → maiúscula (ASCII menos 32)
    int 21h            ; imprime o caractere convertido

    ; Finaliza o programa e retorna ao DOS
    mov ah,4ch         ; função 4Ch = terminar programa
    int 21h

main endp
end main
