package com.example;

import java.util.ArrayList;
import java.util.List;

import static com.almasb.fxgl.dsl.FXGL.texture;
import com.almasb.fxgl.input.UserAction;
import com.almasb.fxgl.scene.SubScene;

import javafx.animation.Animation;
import javafx.animation.KeyFrame;
import javafx.animation.Timeline;
import javafx.geometry.Insets;
import javafx.geometry.Pos;
import javafx.scene.Cursor;
import javafx.scene.Node;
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

// TELA INTRODUTORIA: proposta, regras, controles e power-ups. Aparece uma vez ao abrir o programa.
// SubScene (igual a TelaVencedorScene): o jogo fica pausado por tras ate o jogador confirmar (OK/ENTER/ESPACO).
public class TelaInicialScene extends SubScene {

    private static final String FONTE = "Consolas";
    private static final String TITULO = "PONG BREAKOUT";

    // Setas como caracteres Unicode (dependem do arquivo estar salvo em UTF-8)
    private static final String SETA_CIMA = "↑";
    private static final String SETA_BAIXO = "↓";
    private static final String SETA_ESQUERDA = "←";

    // Medidas dos paineis (px). O de power-ups ocupa a largura dos dois de cima + o espaco entre eles
    private static final double LARGURA_PAINEL = 860;
    private static final double ALTURA_PAINEL = 390;
    private static final double ESPACO_PAINEIS = 40;
    private static final double LARGURA_POWERUPS = LARGURA_PAINEL * 2 + ESPACO_PAINEIS;
    private static final double ALTURA_POWERUPS = 180;
    private static final double PADDING = 26;

    // Cor neon de cada painel
    private static final Color COR_JOGO = Color.web("#ff4fd8");
    private static final Color COR_CONTROLES = Color.web("#3fe0ff");
    private static final Color COR_POWERUPS = Color.web("#7dff5a");
    private static final Color FUNDO_CAIXA = Color.rgb(4, 4, 12, 0.88);

    private static final int BLOCOS_POR_FAIXA = 30;

    // Callback do PongApp (fecha esta SubScene e libera o jogo)
    private final Runnable aoComecar;

    private final List<Timeline> animacoes = new ArrayList<>();

    // Elementos guardados em campos porque o animar() troca a cor deles a cada quadro
    private final List<Text> letrasTitulo = new ArrayList<>();
    private final List<Rectangle> blocosFaixa = new ArrayList<>();
    private final Rectangle moldura;
    private final DropShadow brilhoMoldura = new DropShadow(30, Color.WHITE);
    private Rectangle fundoBotao;
    private Text textoBotao;
    private StackPane botao;

    private boolean botaoEmFoco = false;   // mouse em cima do OK
    private int fase = 0;                  // contador de quadros da animacao
    private boolean encerrada = false;     // evita confirmar duas vezes

    public TelaInicialScene(int larguraTela, int alturaTela, Runnable aoComecar) {
        this.aoComecar = aoComecar;

        // Mesmo GIF do jogo + veu escuro (alpha 0.55) para o texto ficar legivel
        Node fundoCosmico = texture("fundo.gif", larguraTela, alturaTela);
        Rectangle veu = new Rectangle(larguraTela, alturaTela, Color.rgb(2, 2, 12, 0.55));

        // Moldura sem preenchimento; a cor da borda e trocada no animar()
        moldura = new Rectangle(larguraTela - 60, alturaTela - 40);
        moldura.setFill(Color.TRANSPARENT);
        moldura.setStrokeWidth(6);
        moldura.setEffect(brilhoMoldura);

        Text subtitulo = texto("PONG + BREAKOUT NUMA VIAGEM PSICODELICA DE 8 BITS", 28, Color.WHITE);
        subtitulo.setEffect(sombraPixel(Color.web("#000000", 0.9), 3));

        // Paineis "O JOGO" e "CONTROLES" lado a lado
        HBox paineis = new HBox(ESPACO_PAINEIS, criarPainelJogo(), criarPainelControles());
        paineis.setAlignment(Pos.CENTER);

        Text dica = texto("CLIQUE EM OK PARA COMECAR  (OU APERTE ENTER)", 20, Color.web("#aaaaaa"));
        piscar(500, () -> dica.setVisible(!dica.isVisible()));

        // Layout em coluna, de cima para baixo
        VBox conteudo = new VBox(14,
                faixaDeBlocos(), criarTitulo(), subtitulo,
                paineis, criarPainelPowerUps(),
                criarBotaoOk(), dica,
                faixaDeBlocos());
        conteudo.setAlignment(Pos.CENTER);

        // Camadas: fundo -> veu -> moldura -> conteudo -> scanlines (por cima de tudo)
        StackPane raiz = new StackPane(fundoCosmico, veu, moldura, conteudo,
                criarLinhasDeVarredura(larguraTela, alturaTela));
        raiz.setPrefSize(larguraTela, alturaTela);
        getContentRoot().getChildren().add(raiz);

        adicionarTecla(KeyCode.ENTER, this::confirmar);
        adicionarTecla(KeyCode.SPACE, this::confirmar);

        // 1 quadro de animacao a cada 40 ms (~25 por segundo)
        piscar(40, this::animar);
        // Chamada imediata: pinta as cores ja no primeiro quadro (sem esperar 40 ms)
        animar();
    }

    // ---------------------------------------------------------------------------------------------
    // Titulo
    // ---------------------------------------------------------------------------------------------

    // Um Text por letra: assim cada letra pode ter cor e altura proprias (onda arco-iris)
    private HBox criarTitulo() {
        HBox titulo = new HBox(2);
        titulo.setAlignment(Pos.CENTER);
        for (char c : TITULO.toCharArray()) {
            Text letra = texto(String.valueOf(c), 90, Color.WHITE);
            letra.setEffect(sombraPixel(Color.web("#000000", 0.9), 6));
            letrasTitulo.add(letra);
            titulo.getChildren().add(letra);
        }
        return titulo;
    }

    // ---------------------------------------------------------------------------------------------
    // Painel "O JOGO": historia e regras
    // ---------------------------------------------------------------------------------------------

    private StackPane criarPainelJogo() {
        // Largura util = painel menos o padding dos dois lados
        double larguraTexto = LARGURA_PAINEL - 2 * PADDING;

        Text historia = paragrafo(
                "EM 1972 O PONG POPULARIZOU OS FLIPERAMAS. EM 1976 O BREAKOUT ENSINOU O MUNDO "
                + "A QUEBRAR TIJOLOS. AQUI OS DOIS CLASSICOS SE FUNDEM NUMA VIAGEM PELO COSMOS: "
                + "DUELO DE RAQUETES-CANHAO, PAREDE DE TIJOLOS NEON, BOLAS QUE DEIXAM RASTRO "
                + "DE COR E POWER-UPS QUE DISTORCEM A PARTIDA.",
                20, Color.web("#dddddd"), larguraTexto);

        // Regras resumidas (devem bater com a logica do PongApp)
        VBox regras = new VBox(6,
                regra("REBATA A BOLA COM A RAQUETE: ELA GANHA A SUA COR", larguraTexto),
                regra("TIJOLO QUEBRADO PELA SUA BOLA = +1 PONTO", larguraTexto),
                regra("BOLA BRANCA (NO SAQUE) SO REBATE, NAO QUEBRA TIJOLO", larguraTexto),
                regra("BOLA NA PAREDE ATRAS DE VOCE = -4 PONTOS", larguraTexto),
                regra("ACABARAM OS TIJOLOS? VENCE QUEM TIVER MAIS PONTOS!", larguraTexto));

        // Varargs: criarPainel aceita quantos Nodes forem passados no final
        return criarPainel("O JOGO", COR_JOGO, LARGURA_PAINEL, ALTURA_PAINEL, historia, regras);
    }

    // Linha de regra: ">" colorido + texto com quebra de linha
    private HBox regra(String conteudo, double larguraTexto) {
        HBox linha = new HBox(10, texto(">", 20, COR_JOGO),
                paragrafo(conteudo, 20, Color.WHITE, larguraTexto - 30));
        linha.setAlignment(Pos.TOP_LEFT);
        return linha;
    }

    // ---------------------------------------------------------------------------------------------
    // Painel "CONTROLES": teclas de cada jogador e explicacao do canhao
    // ---------------------------------------------------------------------------------------------

    private StackPane criarPainelControles() {
        HBox jogadores = new HBox(40,
                colunaJogador("PLAYER-1", PongApp.COR_JOGADOR1, "W", "S", "D"),
                colunaJogador("PLAYER-2", PongApp.COR_JOGADOR2, SETA_CIMA, SETA_BAIXO, SETA_ESQUERDA));

        Text canhao = paragrafo(
                "O CANHAO NO MEIO DA RAQUETE DISPARA BOLAS EXTRAS NA SUA COR: 3 POR JOGADOR "
                + "(OS CIRCULOS AO LADO DO PLACAR). CADA BOLA DURA 8s E VOCE RECUPERA 1 A CADA 20s.",
                20, Color.web("#dddddd"), LARGURA_PAINEL - 2 * PADDING);

        return criarPainel("CONTROLES", COR_CONTROLES, LARGURA_PAINEL, ALTURA_PAINEL, jogadores, canhao);
    }

    // Coluna de um jogador: nome + linha "MOVER" + linha "DISPARAR BOLA"
    private VBox colunaJogador(String nome, Color cor, String cima, String baixo, String tiro) {
        Text titulo = texto(nome, 26, cor);
        titulo.setEffect(new DropShadow(10, cor));
        return new VBox(12,
                titulo,
                linhaTeclas("MOVER", cor, cima, baixo),
                linhaTeclas("DISPARAR BOLA", cor, tiro));
    }

    // "String... teclas" = varargs: recebe 1 ou mais teclas como array
    private HBox linhaTeclas(String acao, Color cor, String... teclas) {
        HBox linha = new HBox(10);
        linha.setAlignment(Pos.CENTER_LEFT);
        for (String t : teclas) {
            linha.getChildren().add(tecla(t, cor));
        }
        Text descricao = texto(acao, 20, Color.WHITE);
        HBox.setMargin(descricao, new Insets(0, 0, 0, 8));   // 8 px de margem a esquerda
        linha.getChildren().add(descricao);
        return linha;
    }

    // Desenho de tecla: quadrado com borda + letra centralizada (StackPane centraliza por padrao)
    private StackPane tecla(String rotulo, Color cor) {
        Rectangle caixa = new Rectangle(50, 50, Color.rgb(16, 16, 34));
        caixa.setStroke(cor);
        caixa.setStrokeWidth(3);
        caixa.setEffect(sombraPixel(cor.interpolate(Color.BLACK, 0.6), 4));
        return new StackPane(caixa, texto(rotulo, 26, Color.WHITE));
    }

    // ---------------------------------------------------------------------------------------------
    // Painel "POWER-UPS": icone, nome e efeito de cada um
    // ---------------------------------------------------------------------------------------------

    // Os sprites sao os mesmos do enum PowerUpComponent.Tipo (power1.png ... power5.png)
    private StackPane criarPainelPowerUps() {
        HBox cartoes = new HBox(20,
                cartaoPowerUp("power1.png", "BOLA MENOR", Color.web("#ff6a3d"), "A BOLA PRINCIPAL ENCOLHE PELA METADE"),
                cartaoPowerUp("power2.png", "BOLA GIGANTE", Color.web("#7dff5a"), "A BOLA PRINCIPAL FICA 5X MAIOR"),
                cartaoPowerUp("power3.png", "PONTOS 2X", Color.web("#ffcc33"), "SEUS TIJOLOS VALEM 2 PONTOS"),
                cartaoPowerUp("power4.png", "BLOQUEIO", Color.web("#ff3b3b"), "O RIVAL NAO CONSEGUE QUEBRAR TIJOLOS"),
                cartaoPowerUp("power5.png", "CONGELAR", Color.web("#9fe8ff"), "A RAQUETE DO RIVAL FICA TRAVADA"));
        cartoes.setAlignment(Pos.CENTER_LEFT);

        return criarPainel("POWER-UPS  -  ACERTE O ICONE COM A SUA BOLA (EFEITO DURA 4s)",
                COR_POWERUPS, LARGURA_POWERUPS, ALTURA_POWERUPS, cartoes);
    }

    // Cartao: icone (texture do FXGL, carregada de assets/textures) + nome + descricao
    private HBox cartaoPowerUp(String sprite, String nome, Color cor, String efeito) {
        VBox textos = new VBox(4, texto(nome, 20, cor), paragrafo(efeito, 16, Color.web("#cccccc"), 230));
        HBox cartao = new HBox(12, texture(sprite, 76, 76), textos);
        cartao.setAlignment(Pos.CENTER_LEFT);
        cartao.setPrefWidth(320);
        return cartao;
    }

    // ---------------------------------------------------------------------------------------------
    // Botao OK
    // ---------------------------------------------------------------------------------------------

    // Botao feito a mao (Rectangle + Text), e nao um Button do JavaFX, para manter o visual 8-bit
    private StackPane criarBotaoOk() {
        fundoBotao = new Rectangle(240, 76);
        fundoBotao.setStrokeWidth(5);
        fundoBotao.setEffect(sombraPixel(Color.web("#000000", 0.9), 6));
        textoBotao = texto("OK", 50, Color.WHITE);

        botao = new StackPane(fundoBotao, textoBotao);
        botao.setMaxSize(240, 76);   // impede o VBox de esticar o botao
        botao.setCursor(Cursor.HAND);
        // Eventos de mouse: so atualizam a flag; a cor muda no proximo animar()
        botao.setOnMouseEntered(e -> botaoEmFoco = true);
        botao.setOnMouseExited(e -> botaoEmFoco = false);
        botao.setOnMouseClicked(e -> confirmar());
        return botao;
    }

    // Fecha a tela uma unica vez: para as animacoes e chama o callback do PongApp
    private void confirmar() {
        if (encerrada) {
            return;
        }
        encerrada = true;
        animacoes.forEach(Timeline::stop);
        aoComecar.run();
    }

    // ---------------------------------------------------------------------------------------------
    // Animacao psicodelica
    // ---------------------------------------------------------------------------------------------

    // Chamado a cada 40 ms. Usa "fase" como relogio: cores giram no circulo de matiz (0-360 graus)
    private void animar() {
        fase++;
        // % 360: mantem o matiz dentro do circulo de cores
        Color corCiclo = Color.hsb((fase * 3) % 360, 0.85, 1.0);

        // Cada letra: cor defasada 24 graus da vizinha + seno para subir/descer (onda)
        for (int i = 0; i < letrasTitulo.size(); i++) {
            Text letra = letrasTitulo.get(i);
            letra.setFill(Color.hsb((fase * 5 + i * 24) % 360, 0.9, 1.0));
            // sin varia de -1 a 1 -> deslocamento de -8 a +8 px; "+ i * 0.55" defasa as letras
            letra.setTranslateY(Math.sin(fase * 0.12 + i * 0.55) * 8);
        }

        // Faixas: blocosFaixa tem as 2 faixas (60 blocos); "% BLOCOS_POR_FAIXA" faz as duas ficarem iguais
        for (int i = 0; i < blocosFaixa.size(); i++) {
            int posicao = i % BLOCOS_POR_FAIXA;
            blocosFaixa.get(i).setFill(Color.hsb((posicao * 25 + fase * 4) % 360, 0.8, 1.0));
        }

        moldura.setStroke(corCiclo);
        brilhoMoldura.setColor(corCiclo);

        // Botao: com o mouse em cima, preenche com a cor e o texto fica preto (inverte)
        fundoBotao.setStroke(corCiclo);
        fundoBotao.setFill(botaoEmFoco ? corCiclo : Color.rgb(4, 4, 12, 0.95));
        textoBotao.setFill(botaoEmFoco ? Color.BLACK : Color.WHITE);
        // Pulsa entre 95% e 105% do tamanho
        double pulso = 1 + 0.05 * Math.sin(fase * 0.2);
        botao.setScaleX(pulso);
        botao.setScaleY(pulso);
    }

    // ---------------------------------------------------------------------------------------------
    // Auxiliares visuais (mesmo estilo da TelaVencedorScene)
    // ---------------------------------------------------------------------------------------------

    // Painel generico: retangulo com borda neon + cabecalho + itens recebidos (Node... = varargs)
    private StackPane criarPainel(String titulo, Color cor, double largura, double altura, Node... itens) {
        Rectangle caixa = new Rectangle(largura, altura, FUNDO_CAIXA);
        caixa.setStroke(cor);
        caixa.setStrokeWidth(4);
        caixa.setEffect(new DropShadow(18, cor));

        Text cabecalho = texto(titulo, 28, cor);

        VBox corpo = new VBox(14);
        corpo.getChildren().add(cabecalho);
        corpo.getChildren().addAll(itens);
        // Insets(cima, direita, baixo, esquerda)
        corpo.setPadding(new Insets(20, PADDING, 20, PADDING));
        corpo.setPrefSize(largura, altura);
        corpo.setMaxSize(largura, altura);

        StackPane painel = new StackPane(caixa, corpo);
        painel.setMaxSize(largura, altura);
        return painel;
    }

    // Faixa de blocos SEM cor fixa: quem pinta e o animar()
    private HBox faixaDeBlocos() {
        HBox faixa = new HBox(8);
        faixa.setAlignment(Pos.CENTER);
        for (int i = 0; i < BLOCOS_POR_FAIXA; i++) {
            Rectangle bloco = new Rectangle(44, 16);
            bloco.setStroke(Color.rgb(255, 255, 255, 0.75));
            bloco.setStrokeWidth(1.5);
            blocosFaixa.add(bloco);
            faixa.getChildren().add(bloco);
        }
        return faixa;
    }

    // Efeito CRT; mouseTransparent para nao bloquear o clique no OK
    private Pane criarLinhasDeVarredura(int larguraTela, int alturaTela) {
        Pane linhas = new Pane();
        for (int y = 0; y < alturaTela; y += 4) {
            Rectangle linha = new Rectangle(0, y, larguraTela, 2);
            linha.setFill(Color.rgb(0, 0, 0, 0.25));
            linhas.getChildren().add(linha);
        }
        linhas.setMouseTransparent(true);
        return linhas;
    }

    // Uma UserAction por tecla; nomes "TelaInicial-..." diferentes dos da TelaVencedorScene
    private void adicionarTecla(KeyCode tecla, Runnable acao) {
        getInput().addAction(new UserAction("TelaInicial-" + tecla) {
            @Override
            protected void onActionBegin() {
                acao.run();
            }
        }, tecla);
    }

    // Texto monoespacado em negrito
    private Text texto(String conteudo, double tamanho, Color cor) {
        Text texto = new Text(conteudo);
        texto.setFont(Font.font(FONTE, FontWeight.BOLD, tamanho));
        texto.setFill(cor);
        return texto;
    }

    // Texto com quebra automatica de linha na largura dada
    private Text paragrafo(String conteudo, double tamanho, Color cor, double largura) {
        Text texto = texto(conteudo, tamanho, cor);
        texto.setWrappingWidth(largura);
        texto.setLineSpacing(4);
        return texto;
    }

    // Sombra dura (sem desfoque), estilo 8 bits
    private DropShadow sombraPixel(Color cor, double deslocamento) {
        return new DropShadow(BlurType.ONE_PASS_BOX, cor, 0, 1, deslocamento, deslocamento);
    }

    // Timeline em loop infinito; guardada na lista para ser parada no confirmar()
    private void piscar(double intervalo, Runnable acao) {
        Timeline timeline = new Timeline(new KeyFrame(Duration.millis(intervalo), e -> acao.run()));
        timeline.setCycleCount(Animation.INDEFINITE);
        timeline.play();
        animacoes.add(timeline);
    }
}