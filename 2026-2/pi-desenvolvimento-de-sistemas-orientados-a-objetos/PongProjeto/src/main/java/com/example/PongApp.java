package com.example;

import com.almasb.fxgl.app.GameApplication;
import com.almasb.fxgl.app.GameSettings;
import static com.almasb.fxgl.dsl.FXGL.addUINode;
import static com.almasb.fxgl.dsl.FXGL.entityBuilder;
import static com.almasb.fxgl.dsl.FXGL.getAudioPlayer;
import static com.almasb.fxgl.dsl.FXGL.getGameController;
import static com.almasb.fxgl.dsl.FXGL.getGameScene;
import static com.almasb.fxgl.dsl.FXGL.getSceneService;
import static com.almasb.fxgl.dsl.FXGL.loopBGM;
import static com.almasb.fxgl.dsl.FXGL.onCollisionBegin;
import static com.almasb.fxgl.dsl.FXGL.onKey;
import static com.almasb.fxgl.dsl.FXGL.onKeyDown;
import static com.almasb.fxgl.dsl.FXGL.play;
import static com.almasb.fxgl.dsl.FXGL.removeUINode;
import static com.almasb.fxgl.dsl.FXGL.run;
import static com.almasb.fxgl.dsl.FXGL.runOnce;
import static com.almasb.fxgl.dsl.FXGL.texture;
import com.almasb.fxgl.dsl.components.ExpireCleanComponent;
import com.almasb.fxgl.entity.Entity;
import com.almasb.fxgl.entity.components.CollidableComponent;
import com.almasb.fxgl.physics.BoundingShape;
import com.almasb.fxgl.physics.HitBox;

import javafx.animation.Animation;
import javafx.animation.KeyFrame;
import javafx.animation.ScaleTransition;
import javafx.animation.Timeline;
import javafx.geometry.Pos;
import javafx.scene.Node;
import javafx.scene.effect.DropShadow;
import javafx.scene.input.KeyCode;
import javafx.scene.layout.Pane;
import javafx.scene.layout.StackPane;
import javafx.scene.layout.VBox;
import javafx.scene.paint.Color;
import javafx.scene.shape.Circle;
import javafx.scene.shape.Rectangle;
import javafx.scene.text.Font;
import javafx.scene.text.FontWeight;
import javafx.scene.text.Text;
import javafx.util.Duration;

// CLASSE PRINCIPAL. Herda de GameApplication: o FXGL chama sozinho, nesta ordem,
// initSettings -> initInput -> initGame -> initPhysics -> initUI, e depois onUpdate a cada quadro.
// Obs.: "import static ...FXGL.*" permite chamar entityBuilder(), play() etc. sem escrever "FXGL." antes.
public class PongApp extends GameApplication {

    // Tipos de entidade: e por eles que o onCollisionBegin sabe QUEM colidiu com QUEM
    // PAREDE_VERTICAL = teto/chao (rebate em Y); PAREDE_LATERAL = atras das raquetes (rebate em X + penalidade)
    public enum TipoEntidade {
        BOLA, RAQUETE, PAREDE_VERTICAL, PAREDE_LATERAL, TIJOLO
    }

    // public static final: constantes globais, usadas tambem por outras classes (rastro, telas)
    public static final Color COR_JOGADOR1 = Color.RED;
    public static final Color COR_JOGADOR2 = Color.YELLOW;

    // 1920 x 1080 (16:9)
    private static final int LARGURA = 1920;
    private static final int ALTURA = LARGURA * 9 / 16;
    // 50 px: a bola anda ~8 px por quadro, entao nunca "pula" a parede de um quadro para o outro
    private static final int ESPESSURA_PAREDE = 50;

    // Bolas extras (canhao)
    private static final int BOLAS_POR_JOGADOR = 3;
    private static final double DURACAO_BOLA_EXTRA = 8;
    // Tamanho 3 para usar o numero do jogador direto como indice (1 e 2); o indice 0 fica sem uso
    private final int[] bolasRestantes = new int[3];

    // Indicadores (circulos) de bolas restantes ao lado do placar
    private static final double RAIO_INDICADOR = 10;
    private static final double ESPACO_INDICADOR = 30;
    private static final double DISTANCIA_CENTRO = 190;

    // Paineis do placar
    private static final double LARGURA_PAINEL = 140;
    private static final double ALTURA_PAINEL = 76;
    private static final double ESPACO_ENTRE_PAINEIS = 40;
    private static final double Y_PAINEL = 12;

    private PowerUpComponent powerUpComp;

    // Icone do efeito ativo: 40 px para nao cobrir a 1a fileira de tijolos (y = 136)
    private static final double TAMANHO_ICONE = 40;
    private Node iconeEfeito;
    // O que o icone mostra AGORA: comparado no onUpdate para so redesenhar quando mudar
    private PowerUpComponent.Tipo tipoNoIcone;
    private int donoNoIcone;

    // Matriz [jogador][bola]: 3 linhas (0 sem uso) x 3 circulos
    private final Circle[][] indicadores = new Circle[3][BOLAS_POR_JOGADOR];

    // Referencias diretas aos componentes, para chamar os metodos deles no input e nas colisoes
    private BolaComponent bolaComp;
    private RaqueteComponent raquete1Comp;
    private RaqueteComponent raquete2Comp;
    private TijoloComponent tijoloComp;

    // Circulo da bola principal (a cor e trocada quando alguem a rebate)
    private Circle visualBola;

    // Entidades das raquetes: comparadas com "==" na colisao para saber qual foi atingida
    private Entity raquete1;
    private Entity raquete2;

    private int placar1 = 0;
    private int placar2 = 0;
    private Text textoPlacar1;
    private Text textoPlacar2;

    // Trava para nao abrir a tela de vencedor duas vezes
    private boolean fimDeJogo = false;

    // O objeto PongApp e o MESMO entre partidas (startNewGame so chama os init de novo).
    // Por isso esta flag "sobrevive" ao reinicio e a intro aparece so uma vez
    private boolean introMostrada = false;

    // Configuracao da janela (antes de tudo)
    @Override
    protected void initSettings(GameSettings settings) {
        settings.setWidth(LARGURA);
        settings.setHeight(ALTURA);
        settings.setTitle("Pong");
        settings.setVersion("1.0");
    }

    // MONTA A PARTIDA (roda de novo a cada "Jogar de novo")
    @Override
    protected void initGame() {

        // Fundo animado: zIndex -1000 = desenhado atras de tudo. Sem tipo/colisao (so visual)
        entityBuilder()
                .at(0, 0)
                .view(texture("fundo.gif", LARGURA, ALTURA))
                .zIndex(-1000)
                .buildAndAttach();

        // Musica em loop (arquivo em assets/music)
        loopBGM("musica.mp3");
        getGameScene().setBackgroundColor(Color.BLACK);

        // Zera o estado aqui porque o objeto PongApp e reaproveitado entre partidas
        placar1 = 0;
        placar2 = 0;
        fimDeJogo = false;

        bolasRestantes[1] = BOLAS_POR_JOGADOR;
        bolasRestantes[2] = BOLAS_POR_JOGADOR;

        // run(acao, intervalo): timer do FXGL que repete a cada 20 s -> recarrega 1 bola (ate 3)
        run(() -> {
            for (int jogador = 1; jogador <= 2; jogador++) {
                if (bolasRestantes[jogador] < BOLAS_POR_JOGADOR) {
                    bolasRestantes[jogador]++;
                }
            }
            atualizarIndicadores();
        }, Duration.seconds(20));

        criarParedes();

        // Entidade "gerente" sem visual: so carrega o TijoloComponent, que cria os 150 tijolos no onAdded
        tijoloComp = new TijoloComponent(LARGURA, ALTURA);
        // Callback: quando o ultimo tijolo cair, o componente chama mostrarTelaVencedor
        tijoloComp.setAoDestruirTodos(this::mostrarTelaVencedor);
        entityBuilder()
                .with(tijoloComp)
                .buildAndAttach();

        // true = canhao aponta para a direita (raquete da esquerda)
        raquete1Comp = new RaqueteComponent(ALTURA, COR_JOGADOR1, true);
        raquete2Comp = new RaqueteComponent(ALTURA, COR_JOGADOR2, false);

        // Raquete 1 em x = 0; raquete 2 encostada na direita (x = largura da tela - largura da raquete)
        raquete1 = criarRaquete(0, raquete1Comp);
        raquete2 = criarRaquete(LARGURA - RaqueteComponent.LARGURA, raquete2Comp);

        bolaComp = new BolaComponent(LARGURA, ALTURA);
        double raio = BolaComponent.getTamanho() / 2.0;

        // Circle(centroX, centroY, raio, cor): centro em (raio, raio) para o circulo comecar no canto (0,0) da entidade
        visualBola = new Circle(raio, raio, raio, Color.WHITE);

        // PowerUpComponent recebe a bola e as raquetes porque age diretamente sobre elas
        powerUpComp = new PowerUpComponent(LARGURA, ALTURA, bolaComp, raquete1Comp, raquete2Comp);

        // BOLA PRINCIPAL: 1 entidade com 3 componentes (composicao, nao heranca)
        // .at(0, 0) e provisorio: o onAdded do BolaComponent chama reiniciar() e centraliza
        // viewWithBBox: visual + hitbox do mesmo tamanho; CollidableComponent(true): participa das colisoes
        entityBuilder()
                .type(TipoEntidade.BOLA)
                .at(0, 0)
                .viewWithBBox(visualBola)
                .with(new CollidableComponent(true))
                .with(bolaComp)
                .with(powerUpComp)
                .with(new RastroComponent())
                .buildAndAttach();

        // So na 1a partida. runOnce com 0 s = executa no proximo quadro, quando a cena do jogo ja existe
        if (!introMostrada) {
            introMostrada = true;
            runOnce(this::mostrarTelaInicial, Duration.seconds(0));
        }
    }

    // pushSubScene: abre a tela por cima e pausa o jogo. O lambda e o callback do OK (popSubScene fecha)
    private void mostrarTelaInicial() {
        getSceneService().pushSubScene(new TelaInicialScene(LARGURA, ALTURA,
                () -> getSceneService().popSubScene()));
    }

    // Chamado pelo TijoloComponent quando acabam os tijolos
    private void mostrarTelaVencedor() {
        if (fimDeJogo) {
            return;
        }
        fimDeJogo = true;

        // Espera 0.5 s: (1) o jogador ve o ultimo tijolo sumir; (2) nao troca de cena DENTRO da colisao
        // Callbacks: this::reiniciarPartida (jogar de novo) e lambda que fecha o programa (sair)
        runOnce(() -> getSceneService().pushSubScene(new TelaVencedorScene(
                LARGURA, ALTURA, placar1, placar2,
                this::reiniciarPartida,
                () -> getGameController().exit())), Duration.seconds(0.5));
    }

    // JOGAR DE NOVO: fecha a tela, para a musica e recomeca (o FXGL limpa o mundo e chama os init de novo)
    private void reiniciarPartida() {
        getSceneService().popSubScene();
        // Sem isso tocariam duas musicas: o initGame chama loopBGM de novo
        getAudioPlayer().stopAllMusic();
        getGameController().startNewGame();
    }

    // Raquete: so hitbox aqui (bbox); o visual pixel art e desenhado pelo RaqueteComponent
    private Entity criarRaquete(double x, RaqueteComponent comp) {
        return entityBuilder()
                .type(TipoEntidade.RAQUETE)
                // Centralizada na vertical: meio da tela - meia raquete
                .at(x, ALTURA / 2.0 - RaqueteComponent.ALTURA / 2.0)
                .bbox(new HitBox(BoundingShape.box(RaqueteComponent.LARGURA, RaqueteComponent.ALTURA)))
                .with(new CollidableComponent(true))
                .with(comp)
                .buildAndAttach();
    }

    // CANHAO: cria uma bola extra na frente da raquete do jogador (1 ou 2)
    private void soltarBola(int jogador) {
        // Sem municao: ignora a tecla
        if (bolasRestantes[jogador] <= 0) {
            return;
        }
        bolasRestantes[jogador]--;
        atualizarIndicadores();

        double tamanho = BolaComponent.getTamanho();
        double raio = tamanho / 2.0;
        Entity raquete = jogador == 1 ? raquete1 : raquete2;
        // Ternario escolhe o componente certo e ja chama o metodo (efeito de clarao no canhao)
        (jogador == 1 ? raquete1Comp : raquete2Comp).piscarTiro();
        // X: 5 px a frente da raquete (fora dela, para nao colidir logo ao nascer)
        double x = jogador == 1 ? RaqueteComponent.LARGURA + 5 : raquete2.getX() - tamanho - 5;
        // Y: alinhado ao meio da raquete (altura do canhao)
        double y = raquete.getY() + RaqueteComponent.ALTURA / 2.0 - raio;
        Color cor = jogador == 1 ? COR_JOGADOR1 : COR_JOGADOR2;

        // Mesma classe e mesmo TipoEntidade.BOLA da principal -> reaproveita TODAS as colisoes
        // Diferencas: ja nasce colorida, sem power-up/rastro e com ExpireCleanComponent (some apos 8 s)
        BolaComponent comp = new BolaComponent(LARGURA, ALTURA, false);
        entityBuilder()
                .type(TipoEntidade.BOLA)
                .at(x, y)
                .viewWithBBox(new Circle(raio, raio, raio, cor))
                .with(new CollidableComponent(true))
                .with(comp)
                .with(new ExpireCleanComponent(Duration.seconds(DURACAO_BOLA_EXTRA)))
                .buildAndAttach();

        // Chamado DEPOIS do build: o onAdded (que centraliza a bola) ja rodou, e o lancar sobrescreve
        comp.lancar(x, y, jogador == 1 ? 1 : -1, jogador);
    }

    // Mostra so os circulos das bolas disponiveis (i < bolasRestantes -> visivel)
    private void atualizarIndicadores() {
        for (int jogador = 1; jogador <= 2; jogador++) {
            for (int i = 0; i < BOLAS_POR_JOGADOR; i++) {
                indicadores[jogador][i].setVisible(i < bolasRestantes[jogador]);
            }
        }
    }

    // 4 PAREDES INVISIVEIS logo FORA da tela.
    // Por que existem: a regra do projeto e tratar colisao so com onCollisionBegin -> a borda precisa ser uma entidade
    private void criarParedes() {
        // Teto: y = -50 (acima da tela)
        entityBuilder()
                .type(TipoEntidade.PAREDE_VERTICAL)
                .at(0, -ESPESSURA_PAREDE)
                .viewWithBBox(new Rectangle(LARGURA, ESPESSURA_PAREDE, Color.TRANSPARENT))
                .with(new CollidableComponent(true))
                .buildAndAttach();

        // Chao: y = ALTURA (logo abaixo da tela)
        entityBuilder()
                .type(TipoEntidade.PAREDE_VERTICAL)
                .at(0, ALTURA)
                .viewWithBBox(new Rectangle(LARGURA, ESPESSURA_PAREDE, Color.TRANSPARENT))
                .with(new CollidableComponent(true))
                .buildAndAttach();

        // Parede esquerda: x = -50 (atras da raquete 1; substitui o gol)
        entityBuilder()
                .type(TipoEntidade.PAREDE_LATERAL)
                .at(-ESPESSURA_PAREDE, 0)
                .viewWithBBox(new Rectangle(ESPESSURA_PAREDE, ALTURA, Color.TRANSPARENT))
                .with(new CollidableComponent(true))
                .buildAndAttach();

        // Parede direita: x = LARGURA (atras da raquete 2)
        entityBuilder()
                .type(TipoEntidade.PAREDE_LATERAL)
                .at(LARGURA, 0)
                .viewWithBBox(new Rectangle(ESPESSURA_PAREDE, ALTURA, Color.TRANSPARENT))
                .with(new CollidableComponent(true))
                .buildAndAttach();
    }

    // TODAS AS COLISOES DO JOGO. onCollisionBegin(tipoA, tipoB, (a, b) -> ...) dispara 1 vez no INICIO do contato.
    // "b" e sempre a bola que bateu (principal ou extra), por isso se usa o componente DELA, nao o bolaComp
    @Override
    protected void initPhysics() {

        // ---------- BOLA x RAQUETE ----------
        onCollisionBegin(TipoEntidade.BOLA, TipoEntidade.RAQUETE, (b, raquete) -> {
            BolaComponent comp = b.getComponent(BolaComponent.class);
            // Cast: a view guarda Node; sabemos que o 1o filho e o Circle da bola
            Circle circulo = (Circle) b.getViewComponent().getChildren().get(0);

            // "==" compara referencia: e exatamente a entidade raquete1?
            if (raquete == raquete1) {
                // Coloca a bola em x = 25 (frente da raquete 1), sentido +1 (direita) e muda o dono/cor
                comp.rebaterRaquete(RaqueteComponent.LARGURA, 1);
                comp.setUltimoJogador(1);
                circulo.setFill(COR_JOGADOR1);
            } else if (raquete == raquete2) {
                // Frente da raquete 2 = x dela - tamanho ATUAL da bola; sentido -1 (esquerda)
                comp.rebaterRaquete(raquete2.getX() - comp.getTamanhoAtual(), -1);
                comp.setUltimoJogador(2);
                circulo.setFill(COR_JOGADOR2);
            }
            play("batida.wav");
        });

        // ---------- BOLA x TIJOLO ----------
        onCollisionBegin(TipoEntidade.BOLA, TipoEntidade.TIJOLO, (b, tijolo) -> {
            BolaComponent comp = b.getComponent(BolaComponent.class);
            int jogador = comp.getUltimoJogador();

            // Rebate SEMPRE (antes dos testes), mesmo que nao pontue
            comp.rebaterTijolo(tijolo);

            // Bola branca (sem dono): nao quebra, nao pontua
            if (jogador == 0) {
                return;
            }

            // Power-up BLOQUEIO do adversario ativo: nao quebra, nao pontua
            if (powerUpComp.isBloqueadoDePontuar(jogador)) {
                return;
            }

            // Multiplicador: 1 normal, 2 com power-up PONTOS 2X
            int pontos = powerUpComp.getMultiplicadorPontos(jogador);
            if (jogador == 1) {
                placar1 += pontos;
            } else if (jogador == 2) {
                placar2 += pontos;
            }
            atualizarPlacar();

            // Remove o tijolo (e, se foi o ultimo, dispara o fim de jogo)
            tijoloComp.destruir(tijolo);
        });

        // ---------- BOLA x TETO/CHAO ----------
        // Qual parede? Descobre pela posicao: teto tem y negativo
        onCollisionBegin(TipoEntidade.BOLA, TipoEntidade.PAREDE_VERTICAL, (b, parede) -> {
            BolaComponent comp = b.getComponent(BolaComponent.class);
            if (parede.getY() < 0) {
                // Teto: encosta em y = 0 e desce (+1)
                comp.rebaterParede(0, 1);
            } else {
                // Chao: encosta na base e sobe (-1). Tamanho ATUAL por causa da bola gigante
                comp.rebaterParede(ALTURA - comp.getTamanhoAtual(), -1);
            }
        });

        // ---------- BOLA x PAREDE LATERAL (penalidade) ----------
        // Qual parede? x negativo = esquerda (lado do jogador 1)
        onCollisionBegin(TipoEntidade.BOLA, TipoEntidade.PAREDE_LATERAL, (b, parede) -> {
            BolaComponent comp = b.getComponent(BolaComponent.class);

            if (parede.getX() < 0) {
                comp.rebaterParedeLateral(0, 1);
                // -4 para o jogador 1, mas so se ele tiver MAIS de 4 (placar nunca fica negativo)
                // Vale para qualquer bola, de qualquer cor (inclusive a branca)
                if (placar1 > 4) {
                    placar1 -= 4;
                    atualizarPlacar();
                    play("perder.wav");
                }
            } else {
                // Parede direita (lado do jogador 2)
                comp.rebaterParedeLateral(LARGURA - comp.getTamanhoAtual(), -1);

                if (placar2 > 4) {
                    placar2 -= 4;
                    atualizarPlacar();
                    play("perder.wav");
                }
            }
        });
    }

    // INTERFACE (HUD): nos de UI ficam fixos na tela, fora do mundo do jogo (nao colidem)
    @Override
    protected void initUI() {
        textoPlacar1 = new Text(formatarPlacar(0));
        textoPlacar2 = new Text(formatarPlacar(0));

        StackPane painel1 = criarPainelPlacar("PLAYER-1", COR_JOGADOR1, textoPlacar1);
        StackPane painel2 = criarPainelPlacar("PLAYER-2", COR_JOGADOR2, textoPlacar2);

        // Paineis simetricos em relacao ao centro da tela, com 40 px entre eles
        addUINode(painel1, LARGURA / 2.0 - ESPACO_ENTRE_PAINEIS / 2.0 - LARGURA_PAINEL, Y_PAINEL);
        addUINode(painel2, LARGURA / 2.0 + ESPACO_ENTRE_PAINEIS / 2.0, Y_PAINEL);

        // "VS" centralizado: x = centro - metade da largura do proprio texto
        Text versus = new Text("VS");
        versus.setFont(Font.font("Consolas", FontWeight.BOLD, 16));
        versus.setFill(Color.WHITE);
        versus.setOpacity(0.7);
        versus.setEffect(new DropShadow(8, Color.WHITE));
        addUINode(versus, LARGURA / 2.0 - versus.getLayoutBounds().getWidth() / 2.0,
                Y_PAINEL + ALTURA_PAINEL / 2.0 + 6);

        // Indicadores de bolas: "lado" = -1 (esquerda, jogador 1) ou +1 (direita, jogador 2)
        double yIndicador = Y_PAINEL + ALTURA_PAINEL / 2.0;
        for (int jogador = 1; jogador <= 2; jogador++) {
            Color cor = jogador == 1 ? COR_JOGADOR1 : COR_JOGADOR2;
            int lado = jogador == 1 ? -1 : 1;
            for (int i = 0; i < BOLAS_POR_JOGADOR; i++) {
                indicadores[jogador][i] = new Circle(RAIO_INDICADOR, cor);
                indicadores[jogador][i].setEffect(new DropShadow(12, cor));
                // i = 0 mais perto do placar; cada proximo 30 px mais longe
                double x = LARGURA / 2.0 + lado * (DISTANCIA_CENTRO + i * ESPACO_INDICADOR);
                addUINode(indicadores[jogador][i], x, yIndicador);
            }
        }
        atualizarIndicadores();

        // Partida nova: nenhum icone (o PongApp e reaproveitado, entao zera aqui)
        iconeEfeito = null;
        tipoNoIcone = null;
        donoNoIcone = 0;
    }

    // A CADA QUADRO: sincroniza o icone com o efeito ativo do PowerUpComponent
    @Override
    protected void onUpdate(double tpf) {
        PowerUpComponent.Tipo tipo = powerUpComp.getEfeitoAtivo();
        int dono = powerUpComp.getJogadorIcone();
        // Nada mudou desde o ultimo quadro: sai cedo (nao recria o icone 60x por segundo)
        if (tipo == tipoNoIcone && dono == donoNoIcone) {
            return;
        }
        tipoNoIcone = tipo;
        donoNoIcone = dono;

        // Remove o icone antigo
        if (iconeEfeito != null) {
            removeUINode(iconeEfeito);
            iconeEfeito = null;
        }

        // Efeito novo: icone embaixo do placar de quem e afetado (dono 0 = centro da tela)
        if (tipo != null) {
            double centroX = LARGURA / 2.0;
            if (dono == 1) {
                centroX -= ESPACO_ENTRE_PAINEIS / 2.0 + LARGURA_PAINEL / 2.0;   // centro do painel 1
            } else if (dono == 2) {
                centroX += ESPACO_ENTRE_PAINEIS / 2.0 + LARGURA_PAINEL / 2.0;   // centro do painel 2
            }
            iconeEfeito = texture(tipo.getSprite(), TAMANHO_ICONE, TAMANHO_ICONE);
            addUINode(iconeEfeito, centroX - TAMANHO_ICONE / 2.0, Y_PAINEL + ALTURA_PAINEL + 6);
        }
    }

    // Painel de placar estilo fliperama: camadas empilhadas no StackPane
    // (moldura -> borda interna -> textos -> scanlines por cima)
    private StackPane criarPainelPlacar(String titulo, Color cor, Text numero) {
        // Moldura externa na cor do jogador
        Rectangle moldura = new Rectangle(LARGURA_PAINEL, ALTURA_PAINEL);
        moldura.setArcWidth(10);
        moldura.setArcHeight(10);
        moldura.setFill(Color.rgb(4, 4, 12, 0.85));
        moldura.setStroke(cor);
        moldura.setStrokeWidth(3);

        // Borda interna fina -> efeito de borda dupla
        Rectangle interna = new Rectangle(LARGURA_PAINEL - 12, ALTURA_PAINEL - 12);
        interna.setArcWidth(5);
        interna.setArcHeight(5);
        interna.setFill(Color.TRANSPARENT);
        interna.setStroke(Color.web("#ffffff", 0.25));
        interna.setStrokeWidth(1);

        // Scanlines (efeito CRT); mouseTransparent para nao interceptar o mouse
        Pane linhas = new Pane();
        for (double y = 4; y < ALTURA_PAINEL - 4; y += 4) {
            Rectangle linha = new Rectangle(4, y, LARGURA_PAINEL - 8, 1.5);
            linha.setFill(Color.rgb(0, 0, 0, 0.35));
            linhas.getChildren().add(linha);
        }
        linhas.setMouseTransparent(true);

        // Rotulo "PLAYER-1/2" piscando a cada 550 ms (Timeline do JavaFX em loop infinito)
        Text rotulo = new Text(titulo);
        rotulo.setFont(Font.font("Consolas", FontWeight.BOLD, 15));
        rotulo.setFill(cor);
        Timeline piscar = new Timeline(new KeyFrame(Duration.millis(550),
                e -> rotulo.setVisible(!rotulo.isVisible())));
        piscar.setCycleCount(Animation.INDEFINITE);
        piscar.play();

        // Numero do placar: o MESMO objeto Text guardado em textoPlacar1/2 (atualizado depois)
        numero.setFont(Font.font("Consolas", FontWeight.BOLD, 44));
        numero.setFill(Color.WHITE);
        numero.setEffect(new DropShadow(10, cor));

        // Espacamento -4: aproxima rotulo e numero
        VBox conteudo = new VBox(-4, rotulo, numero);
        conteudo.setAlignment(Pos.CENTER);

        StackPane painel = new StackPane(moldura, interna, conteudo, linhas);
        painel.setEffect(new DropShadow(18, cor));
        return painel;
    }

    // %03d: 3 digitos com zeros a esquerda (7 -> "007")
    private String formatarPlacar(int valor) {
        return String.format("%03d", valor);
    }

    // Atualiza os dois placares (so o que mudou vai animar)
    private void atualizarPlacar() {
        atualizarNumero(textoPlacar1, placar1);
        atualizarNumero(textoPlacar2, placar2);
    }

    private void atualizarNumero(Text texto, int valor) {
        String novo = formatarPlacar(valor);
        // Mesmo texto = valor nao mudou -> nao anima
        if (texto.getText().equals(novo)) {
            return;
        }
        texto.setText(novo);

        // "Pulso": comeca em 150% e volta a 100% em 140 ms
        ScaleTransition pulso = new ScaleTransition(Duration.millis(140), texto);
        pulso.setFromX(1.5);
        pulso.setFromY(1.5);
        pulso.setToX(1.0);
        pulso.setToY(1.0);
        pulso.play();
    }

    // CONTROLES
    @Override
    protected void initInput() {
        // onKey: repete a cada quadro ENQUANTO a tecla esta pressionada (movimento continuo)
        // Lambdas: os componentes ainda nao existem aqui (initInput roda antes do initGame);
        // a lambda so le raquete1Comp na hora em que a tecla e apertada
        onKey(KeyCode.W, () -> raquete1Comp.moverCima());
        onKey(KeyCode.S, () -> raquete1Comp.moverBaixo());

        onKey(KeyCode.UP, () -> raquete2Comp.moverCima());
        onKey(KeyCode.DOWN, () -> raquete2Comp.moverBaixo());

        // onKeyDown: dispara UMA vez por aperto (segurar a tecla nao gasta todas as bolas)
        onKeyDown(KeyCode.D, () -> soltarBola(1));
        onKeyDown(KeyCode.LEFT, () -> soltarBola(2));
    }

    // Ponto de entrada: launch() inicia o FXGL, que passa a chamar os init* acima
    public static void main(String[] args) {
        launch(args);
    }
}