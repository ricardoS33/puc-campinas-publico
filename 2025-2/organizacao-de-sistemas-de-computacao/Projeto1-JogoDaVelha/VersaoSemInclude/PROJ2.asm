TITLE JOGODAVELHA
.MODEL SMALL
.STACK 100h

; ==============================================================================
; MACROS
; ==============================================================================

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

; ==============================================================================
; DADOS
; ==============================================================================
.DATA
    MSG1 DB 10,13,'                   | Seja bem-vindo ao Jogo da Velha! |'
         DB 10,13,'   Digite (1) para jogar em DUELO e (2) contra o PC e outro para as REGRAS$'
        
    ENFEITAR DB 10,13,'-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-$'
    ENFEITARMATRIZ DB 10,13,'                                    -------------$'
    ENFEITAR2 DB '->$'
    REGRAS DB 10,13,'*O jogador 1 sempre sera X*'
           DB 10,13,'*O jogador 2 sempre sera O*'
           DB 10,13,'*O primeiro digito da jogada eh a linha (1-3)*'
           DB 10,13,'*O segundo digito da jogada eh a coluna (1-3)*'
           DB 10,13,'*Os espacos vazios sao representados pelo ponto de interrogacao (?)*'
           DB 10,13,'*Caso o jogador digite uma posicao invalida, ele pode tentar novamente*$'
    ; MATRIZ 3x3 linearizada (cada linha = 3 colunas)
    ; Layout na memória: [0,0][0,1][0,2] [1,0][1,1][1,2] [2,0][2,1][2,2]
    MATRIZ DB 3 DUP ('?')
           DB 3 DUP ('?')
           DB 3 DUP ('?')

     MOSTRANDOCOLUNA DB 10,13,'                                      1   2   3 '
                      DB 10,13,'                                      |   |   | '
                      DB 10,13,'                                      V   V   V $'

    MSG3 DB 10,13,'Jogador 1 (X), digite a linha (1-3): $'
    MSG4 DB 10,13,'Jogador 1 (X), digite a coluna (1-3): $'
    MSG5 DB 10,13,'Jogador 2 (O), digite a linha (1-3): $'
    MSG6 DB 10,13,'Jogador 2 (O), digite a coluna (1-3): $'
    MSG7 DB 10,13,'Digite (1) para finalizar e qualquer outro caractere para recomecar: $'

    VITORIA_X_MSG DB 10,13,'Jogador 1 (X) venceu! Parabens! $'
    VITORIA_O_MSG DB 10,13,'Jogador 2 (O) venceu! Parabens! $'
    DEUVELHA DB 10,13,'Fim de jogo, Deu velha! $'
    POSICAO__OCUPADA DB 10,13,'A posicao ja foi ocupada, tente novamente: $'
    NUMERO_INV DB 10,13,'Numero invalido, tem que ser entre (1-3)$'

; ==============================================================================
; CÓDIGO
; ==============================================================================
.CODE

MAIN PROC
    ; O QUE FAZ O PROCEDIMENTO: inicializa o jogo, mostra o menu e direciona para o modo selecionado.
    ; QUAIS AS ENTRADAS: nenhuma direta; lê a opcao do usuario pelo teclado (INT 21h, AH=1).
    ; QUAIS AS SAIDAS: chama JOGO_DUEL_FUNC, JOGO_PC_FUNC ou mostra REGRAS, e encerra com INT 21h AH=4Ch.
    MOV AX,@DATA     ; Inicializa segmento de dados
    MOV DS,AX
MENU:
    MOV AH,9
    MOV DX,OFFSET ENFEITAR
    INT 21H

    ; Exibe mensagem inicial
    MOV AH,9
    MOV DX,OFFSET MSG1
    INT 21H

    MOV DX,OFFSET ENFEITAR
    INT 21H

    PULA_LINHA
    MOV DX,OFFSET ENFEITAR2
    INT 21H

    ; Lê escolha do usuário
    MOV AH,1
    INT 21H
    AND AL,0Fh       ; Máscara para converter ASCII ('1'=31h) para número puro (1)

    CMP AL,1
    JE JOGO_DUEL     ; Se 1, vai para Duelo
    CMP AL,2
    JE JOGO_PC       ; Se 2, vai para PC
    JMP REGRAS_INFO  ; Qualquer outra coisa, mostra regras

JOGO_DUEL:                     ; rótulo que desvia para o modo de jogo em duelo (2 jogadores)
    CALL JOGO_DUEL_FUNC
    JMP ESCOLHA      ; Ao voltar do jogo, pergunta se quer continuar

JOGO_PC:                       ; rótulo que desvia para o modo de jogo contra o computador
    CALL JOGO_PC_FUNC
    JMP ESCOLHA      ; Ao voltar do jogo, pergunta se quer continuar

REGRAS_INFO:                   ; rótulo usado para exibir as regras e retornar ao menu principal
    MOV AH,9
    MOV DX, OFFSET REGRAS
    INT 21H
    JMP MENU         ; Volta para o menu após mostrar regras
ESCOLHA:
    PULA_LINHA
    MOV AH,9
    MOV DX, OFFSET MSG7
    INT 21H
    PULA_LINHA
    MOV DX, OFFSET ENFEITAR2
    INT 21H

    MOV AH,1         ; Lê caractere de opção
    INT 21H
    CMP AL,'1'       ; Se for '1', encerra
    JE FIM
    CALL LIMPA_MATRIZ ; Se não, limpa o tabuleiro e volta ao menu
    JMP MENU
FIM:                           ; rótulo de finalização do programa (retorna ao DOS)
    MOV AH,4Ch
    INT 21H
MAIN ENDP

PRINT_MATRIZ PROC
    ; O QUE FAZ O PROCEDIMENTO: imprime a matriz 3x3 formatada, com cabecalho de colunas e indicacao de linhas.
    ; QUAIS AS ENTRADAS: usa a variavel global MATRIZ (estado do tabuleiro).
    ; QUAIS AS SAIDAS: escreve o tabuleiro formatado na tela (sem alterar registradores originais de CX de quem chamou).
    PUSH CX          ; guarda o valor de CX antes do procedimento
    PULA_LINHA
    MARCACAOUSUARIO_COLUNA
    PULA_LINHA
    MOV AH,9
    MOV DX, OFFSET ENFEITARMATRIZ
    INT 21H
    PULA_LINHA

    XOR AX,AX        ; Zera AX
    XOR BX,BX        ; BX = 0 (Índice base da linha)
    XOR SI,SI        ; SI = 0 (Índice da coluna)
    XOR DX,DX        ; Zera DX
    MOV CX,3         ; 3 linhas para iterar

LINHA_LOOP:                    ; rótulo do loop principal que percorre as linhas da matriz
    CENTRALIZACAO
    MARCACAOUSUARIO_LINHA
    MOV CX,3          ; 3 colunas por linha

COLUNA_LOOP:                   ; rótulo do loop interno que percorre as colunas da matriz
    MOV AL,MATRIZ[BX][SI] ; Carrega o valor da célula atual (X, O ou ?)
    
    ESPACAMENTO
    MOV AH,2
    MOV DL,AL
    INT 21H           ; imprime caractere da casa

    INC SI            ; Próxima coluna
    LOOP COLUNA_LOOP  ; Repete para as 3 colunas
    ESPACAMENTO

    MOV AH,9
    MOV DX, OFFSET ENFEITARMATRIZ
    INT 21H
    PULA_LINHA

    XOR SI,SI         ; Reseta coluna para 0
    ADD BX,3          ; Avança para o início da próxima linha na memória (Linear: +3 bytes)
    POP CX            ; recupera CX usado para linhas (pushado no inicio do loop)

    DEC CX            ; decrementa contador de linhas
    JZ  FIM_LINHAS    ; se chegou a 0, finaliza
    JMP LINHA_LOOP

FIM_LINHAS:                    ; rótulo de saída do loop de impressão das linhas
    POP CX            ; volta com o valor original de CX (backup inicial)
    PULA_LINHA
    RET
PRINT_MATRIZ ENDP

NUMERO_INVALIDO_DUEL_X PROC
    ; O QUE FAZ O PROCEDIMENTO: exibe mensagem de numero invalido para jogadas do jogador X (duelo).
    ; QUAIS AS ENTRADAS: nenhuma direta; usa mensagem NUMERO_INV em .DATA.
    ; QUAIS AS SAIDAS: mensagem exibida na tela; retorna ao chamador sem alterar fluxo de jogo.
    MOV AH,9
    MOV DX, OFFSET NUMERO_INV
    INT 21H
    RET
NUMERO_INVALIDO_DUEL_X ENDP

NUMERO_INVALIDO_DUEL_O PROC
    ; O QUE FAZ O PROCEDIMENTO: exibe mensagem de numero invalido para jogadas do jogador O (duelo).
    ; QUAIS AS ENTRADAS: nenhuma direta; usa mensagem NUMERO_INV em .DATA.
    ; QUAIS AS SAIDAS: mensagem exibida na tela; retorno ao chamador.
    MOV AH,9
    MOV DX, OFFSET NUMERO_INV
    INT 21H
    RET
NUMERO_INVALIDO_DUEL_O ENDP

JOGO_DUEL_FUNC PROC
    ; O QUE FAZ O PROCEDIMENTO: controla o modo duelo (2 jogadores humanos alternando X e O no tabuleiro).
    ; QUAIS AS ENTRADAS: leituras de linha/coluna via teclado; usa e modifica MATRIZ.
    ; QUAIS AS SAIDAS: atualiza MATRIZ, pode chamar VERIFICA_X_VENCEDOR/VERIFICA_O_VENCEDOR/VELHA, ou retornar a MAIN apos o fim do jogo.
    XOR CX,CX
    CALL PRINT_MATRIZ

JOGADAS:                       ; rótulo de início do ciclo de jogadas no modo duelo
JOGADA_X:                      ; rótulo da vez do jogador X (entrada e validação da jogada)
    ; ===== Pede a linha =====
    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21H

    MOV AH,1
    INT 21H

    CMP AL,'3'        ; Validação: maior que 3?
    JA ERRO
    CMP AL, '0'       ; Validação: igual a 0? (deve ser 1-3)
    JE ERRO

    AND AL,0Fh          ; ASCII → número
    DEC AL              ; agora 0..2 (ajuste de base)
    MOV AH,AL           ; linha em AH
    MOV AL,3
    MUL AH              ; AX = linha*3 (Cálculo do offset vertical)

    PUSH AX             ; Salva deslocamento da linha

    ; ===== Pede a coluna =====
    MOV AH,9
    MOV DX,OFFSET MSG4
    INT 21H

    MOV AH,1
    INT 21H

    CMP AL,'3'
    JA ERRO
    CMP AL, '0'
    JE ERRO

    AND AL,0Fh          ; deixa em numero
    DEC AL              ; coluna 0..2 (ajuste de base)

    XOR AH,AH           ; Zera AH para evitar lixo
    MOV SI,AX           ; SI = deslocamento da coluna
    POP AX              ; Recupera deslocamento da linha
    MOV BX,AX           ; BX = deslocamento da linha

    ; ===== Verifica e marca X na posição =====
    ; Endereço final = Base Matriz + BX (linha) + SI (coluna)
    CMP MATRIZ[BX][SI],'X'
    JE OCUPAX           ; Se já tem X, erro
    CMP MATRIZ[BX][SI],'O'
    JE OCUPAX           ; Se já tem O, erro

    MOV MATRIZ[BX][SI],'X' ; Grava a jogada
    CALL PRINT_MATRIZ
    XOR DX,DX
    MOV AL,'X'
    CALL VERIFICA_VENCEDOR ; Verifica se X ganhou
    CMP DH,1
    JE RETORNOMAIN      ; Se flag de vitória ativa, sai
    INC CX              ; Incrementa contador de jogadas totais
    CMP CX,9            ; Se chegou a 9 jogadas e ninguém ganhou
    JE VELHA1           ; Deu velha
    JMP JOGADA_O        ; Passa a vez
    OCUPAX:
    JMP POS_OCUPADA_x

VELHA1:                         ; rótulo usado quando atinge 9 jogadas e não há vencedor (empate)
    JMP EMPATE

ERRO:                           ; rótulo de erro de entrada (linha/coluna inválida) para o jogador X
    JMP ERRO_DUEL_X

JOGADA_O:                       ; rótulo da vez do jogador O (entrada e validação da jogada)
    ; ===== Pede a linha =====
    MOV AH,9
    MOV DX,OFFSET MSG5
    INT 21H

    MOV AH,1
    INT 21H

    CMP AL,'3'
    JA ERRO_DUEL_O
    CMP AL, '0'
    JE ERRO_DUEL_O

    AND AL,0Fh          ; ASCII → número
    DEC AL              ; agora 0..2
    MOV AH,AL           ; linha em AH
    MOV AL,3
    MUL AH              ; AX = linha*3

    PUSH AX             ; Salva deslocamento da linha

    ; ===== Pede a coluna =====
    MOV AH,9
    MOV DX,OFFSET MSG6
    INT 21H

    MOV AH,1
    INT 21H

    CMP AL,'3'
    JA NUMERO_INVALIDO_DUEL2
    CMP AL, '0'
    JE NUMERO_INVALIDO_DUEL2

    AND AL,0Fh
    DEC AL              ; coluna 0..2

    XOR AH,AH           ; Zera AH para evitar lixo
    MOV SI,AX           ; SI = deslocamento da coluna
    POP AX              ; Recupera deslocamento da linha
    MOV BX,AX           ; BX = deslocamento da linha

    ; ===== Verifica e marca O na posição =====
    CMP MATRIZ[BX][SI],'X'
    JE POS_OCUPADA_O
    CMP MATRIZ[BX][SI],'O'
    JE POS_OCUPADA_O

    MOV MATRIZ[BX][SI],'O' ; Grava jogada
    INC CX                 ; Incrementa jogadas totais

    ; ===== Mostra a matriz =====
    CALL PRINT_MATRIZ
    XOR DX,DX
    MOV AL,'O'
    CALL VERIFICA_VENCEDOR ; Verifica se O ganhou
    CMP DH,1
    JE RETORNOMAIN

    JMP JOGADA_X           ; Volta para X

RETORNOMAIN:
RET
POS_OCUPADA_X:                  ; rótulo para tratar posição já ocupada na jogada do X
    MOV AH,9
    MOV DX,OFFSET POSICAO__OCUPADA
    INT 21H
    JMP JOGADA_X

POS_OCUPADA_O:                  ; rótulo para tratar posição já ocupada na jogada do O
    MOV AH,9
    MOV DX,OFFSET POSICAO__OCUPADA
    INT 21H
    JMP JOGADA_O

ERRO_DUEL_X:                    ; rótulo que trata número inválido digitado pelo jogador X
    CALL NUMERO_INVALIDO_DUEL_X
    JMP JOGADA_X

ERRO_DUEL_O:                    ; rótulo que trata número inválido digitado pelo jogador O
    CALL NUMERO_INVALIDO_DUEL_O
    JMP JOGADA_O
    RET

NUMERO_INVALIDO_DUEL2:          ; rótulo auxiliar para erro de coluna do jogador O
    CALL NUMERO_INVALIDO_DUEL_O
    JMP JOGADA_O
EMPATE:                         ; rótulo que representa a situação de empate no modo duelo
    CALL VELHA
    RET
JOGO_DUEL_FUNC ENDP


JOGO_PC_FUNC PROC
    ; O QUE FAZ O PROCEDIMENTO: controla o modo de jogo contra o computador (humano = X, PC = O).
    ; QUAIS AS ENTRADAS: leituras de linha/coluna via teclado para o jogador; MATRIZ global usada.
    ; QUAIS AS SAIDAS: atualiza MATRIZ, pode chamar VERIFICAX_VENCEDOR/VERIFICAO_VENCEDOR/VELHA e retornar à MAIN.
    CALL PRINT_MATRIZ
    XOR CX,CX            ; CX será o contador de jogadas

JOGADAS2:                       ; rótulo de início do ciclo de jogadas no modo contra o PC
JOGADA_X_SOLO:                  ; rótulo da jogada do jogador humano no modo solo
    ; ===== Pede a linha =====
    MOV AH,9
    MOV DX,OFFSET MSG3
    INT 21H

    MOV AH,1
    INT 21H
         
    CMP AL,'3'
    JA ERRO_SOLO
    CMP AL, '0'
    JE ERRO_SOLO

    AND AL,0Fh          ; ASCII → número
    DEC AL              ; agora 0..2
    MOV AH,AL           ; linha em AH
    MOV AL,3
    MUL AH              ; AX = linha*3

    PUSH AX             ; Salva deslocamento da linha

    ; ===== Pede a coluna =====
    MOV AH,9
    MOV DX,OFFSET MSG4
    INT 21H

    MOV AH,1
    INT 21H

    CMP AL,'3'
    JA ERRO_SOLO
    CMP AL, '0'
    JE ERRO_SOLO

    AND AL,0Fh          ; deixa em numero
    DEC AL              ; coluna 0..2

    XOR AH,AH           ; Zera AH para evitar lixo
    MOV SI,AX           ; SI = deslocamento da coluna
    POP AX              ; Recupera deslocamento da linha
    MOV BX,AX           ; BX = deslocamento da linha

    ; ===== Verifica e marca X na posição =====
    CMP MATRIZ[BX][SI],'X'
    JE POS_OCUPADA_SOLO
    CMP MATRIZ[BX][SI],'O'
    JE POS_OCUPADA_SOLO

    MOV MATRIZ[BX][SI],'X'
    CALL PRINT_MATRIZ
    XOR DX,DX
    MOV AL,'X'
    CALL VERIFICA_VENCEDOR
    CMP DH,1
    JE RETORNO_SOLO

    INC CX
    CMP CX,9
    JE EMPATESOLO
    JMP JOGADAPC
 ERRO_SOLO:                       ; rótulo de erro de número inválido no modo solo
    CALL NUMERO_INVALIDO_SOLO
    JMP JOGADA_X_SOLO
JOGADAPC:
    ; ===== PC busca o próximo espaco para marcar O ====
    ; Estratégia Simples: Varre a matriz linearmente e pega a primeira vaga ('?')
    XOR SI,SI
    XOR BX,BX
    PUSH CX
LINHA_LOOP2:                     ; rótulo do loop que varre as linhas para o PC procurar posição livre
    PUSH CX            ; Salva contador de linhas 
    MOV CX,3           ; 3 colunas

COLUNA_LOOP2:                    ; rótulo do loop que varre as colunas para o PC procurar posição livre
    CMP MATRIZ[BX][SI],'?'
    JE MARCAR_O      ; Achou vaga!
        
    INC SI
    LOOP COLUNA_LOOP2
    XOR SI,SI
    ADD BX,3
    POP CX
    LOOP LINHA_LOOP2

MARCAR_O:                        ; rótulo onde o PC finalmente marca 'O' na primeira casa livre
    MOV MATRIZ[BX][SI],'O'
    POP CX
    POP CX
    INC CX           ; Conta a jogada do PC
    CALL PRINT_MATRIZ
    XOR DX,DX
    MOV AL,'O'
    CALL VERIFICA_VENCEDOR
    CMP DH,1
    JE RETORNO_SOLO
    JMP JOGADA_X_SOLO

RETORNO_SOLO:
    RET    
POS_OCUPADA_SOLO:                ; rótulo para tratar casa ocupada no modo solo (jogador tenta posição já usada)
    MOV AH,9
    MOV DX,OFFSET POSICAO__OCUPADA
    INT 21H
    JMP JOGADA_X_SOLO

EMPATESOLO:
    CALL VELHA
    RET
JOGO_PC_FUNC ENDP

; ===================== VERIFICA SE X ou O VENCEU =====================
VERIFICA_VENCEDOR PROC
    ; O QUE FAZ O PROCEDIMENTO: verifica se o jogador venceu (linhas, colunas ou diagonais).
    ; QUAIS AS ENTRADAS: leitura da MATRIZ global; AL contém o simbolo a verificar ('X' ou 'O').
    ; QUAIS AS SAIDAS: se X ou O venceu, imprime VITORIA_X_MSG e encerra o jogo; senao apenas RET.
     ; ---------- DIAGONAL PRINCIPAL ----------
    CMP MATRIZ[0][0],AL
    JNE DIAG_SEC_X
    CMP MATRIZ[3][1],AL
    JNE DIAG_SEC_X
    CMP MATRIZ[6][2],AL
    JE  VITORIA_X_IDA
    JMP DIAG_SEC_X

VITORIA_X_IDA:                   ; rótulo intermediário para desviar diretamente à rotina de vitória de X
    JMP VITORIA_X

    ; ---------- DIAGONAL SECUNDARIA ----------
DIAG_SEC_X:                       ; rótulo que inicia a verificação da diagonal secundária 
    CMP MATRIZ[0][2],AL
    JNE COLUNA1
    CMP MATRIZ[3][1],AL
    JNE COLUNA1
    CMP MATRIZ[6][0],AL
    JE  VITORIA
    ; ---------- COLUNAS ----------
COLUNA1:                        ; rótulo da verificação da primeira coluna 
    CMP MATRIZ[0][0],AL
    JNE COLUNA2
    CMP MATRIZ[3][0],AL
    JNE COLUNA2
    CMP MATRIZ[6][0],AL
    JE  VITORIA

COLUNA2:                        ; rótulo da verificação da segunda coluna 
    CMP MATRIZ[0][1],AL
    JNE COLUNA3
    CMP MATRIZ[3][1],AL
    JNE COLUNA3
    CMP MATRIZ[6][1],AL
    JE  VITORIA

COLUNA3:                        ; rótulo da verificação da terceira coluna 
    CMP MATRIZ[0][2],AL
    JNE LINHA1
    CMP MATRIZ[3][2],AL
    JNE LINHA1
    CMP MATRIZ[6][2],AL
    JE  VITORIA

    ; ---------- LINHAS ----------
LINHA1:                         ; rótulo da verificação da primeira linha 
    CMP MATRIZ[0][0],AL
    JNE LINHA2
    CMP MATRIZ[0][1],AL
    JNE LINHA2
    CMP MATRIZ[0][2],AL
    JE  VITORIA

LINHA2:                         ; rótulo da verificação da segunda linha 
    CMP MATRIZ[3][0],AL
    JNE LINHA3
    CMP MATRIZ[3][1],AL
    JNE LINHA3
    CMP MATRIZ[3][2],AL
    JE  VITORIA

LINHA3:                         ; rótulo da verificação da terceira linha 
    CMP MATRIZ[6][0],AL
    JNE FIM_VERIFICA
    CMP MATRIZ[6][1],AL
    JNE FIM_VERIFICA
    CMP MATRIZ[6][2],AL
    JE  VITORIA
    
FIM_VERIFICA:                    ; rótulo de saída quando não há vitória de 
    RET ; nao houve vitoria  

VITORIA:
 CMP AL,'X'
 JE VITORIA_X
 JMP VITORIA_O
VITORIA_O:
    MOV AH,9
    MOV DX,OFFSET VITORIA_O_MSG
    INT 21H
    MOV DH,1         ; Flag de vitoria ativa
    RET
VITORIA_X:                        ; rótulo da rotina final quando X vence o jogo
    MOV AH,9
    MOV DX,OFFSET VITORIA_X_MSG
    INT 21H
    MOV DH,1         ; Flag de vitoria ativa
    RET
VERIFICA_VENCEDOR ENDP

NUMERO_INVALIDO_SOLO PROC
    ; O QUE FAZ O PROCEDIMENTO: exibe mensagem de numero invalido no modo solo (contra o PC).
    ; QUAIS AS ENTRADAS: nenhuma; usa a string NUMERO_INV.
    ; QUAIS AS SAIDAS: mensagem na tela e RET para o chamador.
    MOV AH,9
    MOV DX, OFFSET NUMERO_INV
    INT 21H
    RET
NUMERO_INVALIDO_SOLO ENDP

VELHA PROC
    ; O QUE FAZ O PROCEDIMENTO: imprime a mensagem de empate ("Deu velha!") e termina o programa.
    ; QUAIS AS ENTRADAS: nenhuma.
    ; QUAIS AS SAIDAS: mensagem na tela.
    MOV AH,9
    MOV DX,OFFSET DEUVELHA
    INT 21H
    
    MOV DH,1         ; Flag de fim de jogo (embora sem vencedor)
    RET
VELHA ENDP

LIMPA_MATRIZ PROC
    ; O QUE FAZ O PROCEDIMENTO: Reseta todas as posições da matriz para '?' (estado inicial).
    ; QUAIS AS ENTRADAS: Variavel global MATRIZ.
    ; QUAIS AS SAIDAS: MATRIZ preenchida com '?'.
    PUSH_ALL         ; Salva registradores para não afetar quem chamou
    XOR BX,BX        ; Índice da linha = 0
    XOR SI,SI        ; Índice da coluna = 0
    MOV CX,3         ; Loop externo (3 linhas)
    LINHA_LOOP3:                     ; rótulo do loop que varre as linhas
    PUSH CX            ; Salva contador de linhas 
    MOV CX,3           ; 3 colunas

COLUNA_LOOP3:                    ; rótulo do loop que varre as colunas
    MOV MATRIZ[BX][SI],'?' ; Preenche com ?
        
    INC SI             ; Próxima coluna
    LOOP COLUNA_LOOP3
    XOR SI,SI          ; Reseta coluna
    ADD BX,3           ; Avança linha
    POP CX             ; Recupera contador de linhas
    LOOP LINHA_LOOP3
    
    POP_ALL            ; Restaura registradores
    RET
LIMPA_MATRIZ ENDP
END MAIN