title somador
.model small
.data
    msg1 db 10,13,'Digite o primeiro numero: $'
    msg2 db 10,13,'Digite o segundo numero: $'
    msg3 db 10,13,'A soma dos numeros e: $'
.code
main proc
    mov ax,@data
    mov ds,ax

    ;  Primeiro número 
    mov ah,9
    lea dx,msg1
    int 21h
    mov ah,1
    int 21h
    sub al,'0'
    mov bl,al       ; guardar primeiro número

    ;  Segundo número 
    mov ah,9
    lea dx,msg2
    int 21h
    mov ah,1
    int 21h
    sub al,'0'
    mov bh,al       ; guardar segundo número

    ;  Mostrar mensagem 
    mov ah,9
    lea dx,msg3
    int 21h

    ;  Somar e imprimir 
    add bl,bh       ; somar segundo número
    add bl,'0'      ; converter para ASCII
    mov dl,bl
    mov ah,2 ;printa o dl na tela
    int 21h

    ; Finalizar 
    mov ah,4Ch
    int 21h
main endp
end main