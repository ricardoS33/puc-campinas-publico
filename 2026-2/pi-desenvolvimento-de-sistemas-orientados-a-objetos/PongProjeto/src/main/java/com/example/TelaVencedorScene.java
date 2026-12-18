package com.example;

import java.util.ArrayList;
import java.util.List;

import com.almasb.fxgl.input.UserAction;
import com.almasb.fxgl.scene.SubScene;

import javafx.animation.Animation;
import javafx.animation.KeyFrame;
import javafx.animation.Timeline;
import javafx.geometry.Pos;
import javafx.scene.effect.BlurType;
import javafx.scene.effect.DropShadow;
import javafx.scene.input.KeyCode;
import javafx.scene.layout.HBox;
import javafx.scene.layout.Pane;
import javafx.scene.layout.StackPane;
import javafx.scene.layout.VBox;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.scene.text.Font;
import javafx.scene.text.FontWeight;
import javafx.scene.text.Text;
import javafx.util.Duration;

// TELA DE FIM DE JOGO (vencedor/empate, placar final, menu JOGAR DE NOVO / SAIR).
// Herda de SubScene (FXGL): fica por cima do jogo, que PAUSA enquanto ela esta aberta,
// e tem o seu proprio Input (as teclas daqui nao movem as raquetes).
public class TelaVencedorScene extends SubScene {

    private static final String FONTE = "Consolas";

    // Pixel art do trofeu: cada 'X' vira um quadrado de 9x9 px; '.' fica vazio
    private static final String[] TROFEU = {
        "..XXXXXXXX..",
        "XXXXXXXXXXXX",
        "X.XXXXXXXX.X",
        "X.XXXXXXXX.X",
        "XXXXXXXXXXXX",
        "..XXXXXXXX..",
        "...XXXXXX...",
        ".....XX.....",
        ".....XX.....",
        "...XXXXXX...",
        "..XXXXXXXX.."
    };
    private static final int TAMANHO_PIXEL = 9;

    private static final String[] ROTULOS_MENU = { "JOGAR DE NOVO", "SAIR" };

    // Callbacks: a TELA nao sabe reiniciar nem fechar o jogo; quem decide e o PongApp
    // (baixo acoplamento: a tela so "avisa" a escolha)
    private final Runnable aoReiniciar;
    private final Runnable aoSair;
    // Cor do vencedor (branco no empate), usada em toda a tela
    private final Color corDestaque;

    // Guardadas para poder parar as animacoes ao sair da tela
    private final List<Timeline> animacoes = new ArrayList<>();

    // Estado do menu
    private final Text[] setas = new Text[ROTULOS_MENU.length];
    private final Text[] opcoes = new Text[ROTULOS_MENU.length];
    private int selecionado = 0;          // 0 = jogar de novo, 1 = sair
    private boolean setaVisivel = true;
    // Evita executar a escolha duas vezes (ex.: ENTER + clique)
    private boolean encerrada = false;

    public TelaVencedorScene(int larguraTela, int alturaTela, int placar1, int placar2,
                             Runnable aoReiniciar, Runnable aoSair) {
        this.aoReiniciar = aoReiniciar;
        this.aoSair = aoSair;

        // Ternario encadeado: 1 se placar1 maior, 2 se placar2 maior, 0 se empate
        int vencedor = placar1 > placar2 ? 1 : (placar2 > placar1 ? 2 : 0);
        corDestaque = vencedor == 1 ? PongApp.COR_JOGADOR1
                : vencedor == 2 ? PongApp.COR_JOGADOR2 : Color.WHITE;
        String textoTitulo = vencedor == 0 ? "EMPATE!" : "PLAYER-" + vencedor + " VENCEU!";

        // Fundo quase opaco (alpha 0.9): o jogo pausado aparece levemente por tras
        Rectangle fundo = new Rectangle(larguraTela, alturaTela, Color.rgb(2, 2, 12, 0.9));

        // Moldura na cor do vencedor
        Rectangle moldura = new Rectangle(larguraTela - 120, alturaTela - 120);
        moldura.setFill(Color.TRANSPARENT);
        moldura.setStroke(corDestaque);
        moldura.setStrokeWidth(6);

        Text fim = texto("FIM DE JOGO", 40, Color.WHITE);

        // Titulo piscando a cada 550 ms (alterna visivel/invisivel)
        Text titulo = texto(textoTitulo, 92, corDestaque);
        titulo.setEffect(sombraPixel(Color.web("#000000", 0.9), 6));
        piscar(550, () -> titulo.setVisible(!titulo.isVisible()));

        Text subtitulo = texto("TODOS OS TIJOLOS FORAM QUEBRADOS", 24, Color.web("#bbbbbb"));

        // Placar final lado a lado (HBox = linha horizontal, 40 px entre itens)
        HBox placares = new HBox(40,
                criarCaixaPlacar("PLAYER-1", placar1, PongApp.COR_JOGADOR1, vencedor == 1),
                texto("VS", 30, Color.WHITE),
                criarCaixaPlacar("PLAYER-2", placar2, PongApp.COR_JOGADOR2, vencedor == 2));
        placares.setAlignment(Pos.CENTER);

        // VBox = coluna vertical: a ordem dos argumentos e a ordem na tela (de cima para baixo)
        VBox conteudo = new VBox(22,
                faixaDeBlocos(), fim, criarTrofeu(), titulo, subtitulo,
                placares, criarMenu(),
                texto("W/S OU SETAS: ESCOLHER     ENTER: CONFIRMAR", 20, Color.web("#888888")),
                faixaDeBlocos());
        conteudo.setAlignment(Pos.CENTER);

        // StackPane = camadas empilhadas (1o argumento fica no fundo, ultimo por cima)
        StackPane raiz = new StackPane(fundo, moldura, conteudo, criarLinhasDeVarredura(larguraTela, alturaTela));
        raiz.setPrefSize(larguraTela, alturaTela);
        getContentRoot().getChildren().add(raiz);

        // Teclas desta tela (registradas no Input da SubScene, nao no do jogo)
        adicionarTecla(KeyCode.UP, () -> mover(-1));
        adicionarTecla(KeyCode.W, () -> mover(-1));
        adicionarTecla(KeyCode.DOWN, () -> mover(1));
        adicionarTecla(KeyCode.S, () -> mover(1));
        adicionarTecla(KeyCode.ENTER, this::confirmar);   // this::confirmar = referencia de metodo
        adicionarTecla(KeyCode.SPACE, this::confirmar);

        // Seta ">" da opcao escolhida piscando
        piscar(450, () -> {
            setaVisivel = !setaVisivel;
            atualizarMenu();
        });
        atualizarMenu();
    }

    // Menu: cada linha = seta + texto. Funciona com teclado e mouse
    private VBox criarMenu() {
        VBox menu = new VBox(14);
        menu.setAlignment(Pos.CENTER_LEFT);

        for (int i = 0; i < ROTULOS_MENU.length; i++) {
            // Copia "final" de i: a lambda abaixo nao pode usar a variavel do for, que muda
            final int indice = i;
            setas[i] = texto(">", 44, Color.WHITE);
            opcoes[i] = texto(ROTULOS_MENU[i], 44, Color.WHITE);

            HBox linha = new HBox(16, setas[i], opcoes[i]);
            linha.setAlignment(Pos.CENTER_LEFT);
            // Mouse em cima seleciona; clique confirma
            linha.setOnMouseEntered(e -> {
                selecionado = indice;
                atualizarMenu();
            });
            linha.setOnMouseClicked(e -> confirmar());
            menu.getChildren().add(linha);
        }

        // VBox externa centraliza o bloco; a interna mantem as opcoes alinhadas a esquerda
        VBox centro = new VBox(menu);
        centro.setAlignment(Pos.CENTER);
        return centro;
    }

    // Redesenha o menu: opcao escolhida colorida + seta piscando; as outras cinza e sem seta
    private void atualizarMenu() {
        for (int i = 0; i < opcoes.length; i++) {
            boolean ativa = i == selecionado;
            opcoes[i].setFill(ativa ? corDestaque : Color.web("#777777"));
            setas[i].setFill(corDestaque);
            // Opacidade 0 em vez de setVisible: a seta continua ocupando espaco (texto nao "pula")
            setas[i].setOpacity(ativa && setaVisivel ? 1 : 0);
        }
    }

    // Move a selecao com "volta" (modulo): de SAIR descendo volta para JOGAR DE NOVO
    // O "+ opcoes.length" evita resto negativo quando delta = -1
    private void mover(int delta) {
        selecionado = (selecionado + delta + opcoes.length) % opcoes.length;
        setaVisivel = true;
        atualizarMenu();
    }

    // Executa a opcao escolhida (uma unica vez)
    private void confirmar() {
        if (encerrada) {
            return;
        }
        encerrada = true;
        // Para os Timelines: sao do JavaFX e continuariam rodando mesmo com a tela fechada
        animacoes.forEach(Timeline::stop);
        if (selecionado == 0) {
            aoReiniciar.run();
        } else {
            aoSair.run();
        }
    }

    // Cria uma UserAction (FXGL) para a tecla. Nome unico por tecla, pois o FXGL nao aceita nomes repetidos
    // Classe anonima: sobrescreve onActionBegin (disparado uma vez ao apertar)
    private void adicionarTecla(KeyCode tecla, Runnable acao) {
        getInput().addAction(new UserAction("TelaFinal-" + tecla) {
            @Override
            protected void onActionBegin() {
                acao.run();
            }
        }, tecla);
    }

    // Caixa de placar: retangulo + textos empilhados (StackPane). So o vencedor ganha brilho
    private StackPane criarCaixaPlacar(String nome, int pontos, Color cor, boolean vencedor) {
        Rectangle caixa = new Rectangle(240, 120, Color.rgb(4, 4, 12, 0.9));
        caixa.setStroke(cor);
        caixa.setStrokeWidth(4);

        // %03d = inteiro com 3 digitos, zeros a esquerda (7 -> "007")
        VBox textos = new VBox(-2, texto(nome, 22, cor), texto(String.format("%03d", pontos), 62, Color.WHITE));
        textos.setAlignment(Pos.CENTER);

        StackPane painel = new StackPane(caixa, textos);
        if (vencedor) {
            painel.setEffect(new DropShadow(26, cor));
        }
        return painel;
    }

    // Percorre a matriz TROFEU e cria um Rectangle para cada 'X'
    private Pane criarTrofeu() {
        Pane trofeu = new Pane();
        double largura = TROFEU[0].length() * TAMANHO_PIXEL;
        double altura = TROFEU.length * TAMANHO_PIXEL;
        // Pref/min/max iguais: tamanho fixo, o VBox nao estica nem encolhe o trofeu
        trofeu.setPrefSize(largura, altura);
        trofeu.setMinSize(largura, altura);
        trofeu.setMaxSize(largura, altura);

        Color brilho = corDestaque.interpolate(Color.WHITE, 0.55);
        for (int linha = 0; linha < TROFEU.length; linha++) {
            for (int coluna = 0; coluna < TROFEU[linha].length(); coluna++) {
                if (TROFEU[linha].charAt(coluna) != 'X') {
                    continue;
                }
                // Coluna 3, linhas 1-4: faixa clara = reflexo da taca
                boolean reflexo = coluna == 3 && linha >= 1 && linha <= 4;
                // Posicao = indice * tamanho do pixel
                Rectangle pixel = new Rectangle(coluna * TAMANHO_PIXEL, linha * TAMANHO_PIXEL,
                        TAMANHO_PIXEL, TAMANHO_PIXEL);
                pixel.setFill(reflexo ? brilho : corDestaque);
                trofeu.getChildren().add(pixel);
            }
        }
        return trofeu;
    }

    // Faixa decorativa: 19 blocos com o mesmo estilo dos tijolos (matiz muda 50 graus por bloco)
    private HBox faixaDeBlocos() {
        HBox faixa = new HBox(8);
        faixa.setAlignment(Pos.CENTER);
        for (int i = 0; i < 19; i++) {
            Rectangle bloco = new Rectangle(44, 16, Color.hsb(i * 50, 0.8, 1.0));
            bloco.setStroke(Color.rgb(255, 255, 255, 0.75));
            bloco.setStrokeWidth(1.5);
            faixa.getChildren().add(bloco);
        }
        return faixa;
    }

    // Efeito CRT: uma linha preta translucida de 2 px a cada 4 px de altura
    private Pane criarLinhasDeVarredura(int larguraTela, int alturaTela) {
        Pane linhas = new Pane();
        for (int y = 0; y < alturaTela; y += 4) {
            Rectangle linha = new Rectangle(0, y, larguraTela, 2);
            linha.setFill(Color.rgb(0, 0, 0, 0.25));
            linhas.getChildren().add(linha);
        }
        // Camada de cima nao pode "roubar" o clique do menu
        linhas.setMouseTransparent(true);
        return linhas;
    }

    // Metodo auxiliar: evita repetir fonte/tamanho/cor em todo Text
    private Text texto(String conteudo, double tamanho, Color cor) {
        Text texto = new Text(conteudo);
        texto.setFont(Font.font(FONTE, FontWeight.BOLD, tamanho));
        texto.setFill(cor);
        return texto;
    }

    // Sombra sem desfoque (raio 0), deslocada -> sombra "dura" de 8 bits
    private DropShadow sombraPixel(Color cor, double deslocamento) {
        return new DropShadow(BlurType.ONE_PASS_BOX, cor, 0, 1, deslocamento, deslocamento);
    }

    // Timeline do JavaFX: KeyFrame a cada "intervalo" ms, repetindo para sempre (INDEFINITE)
    private void piscar(double intervalo, Runnable acao) {
        Timeline piscar = new Timeline(new KeyFrame(Duration.millis(intervalo), e -> acao.run()));
        piscar.setCycleCount(Animation.INDEFINITE);
        piscar.play();
        animacoes.add(piscar);
    }
}