package com.example;

import java.util.ArrayList;
import java.util.List;

import com.almasb.fxgl.entity.component.Component;

import javafx.scene.Group;
import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;

// COMPONENTE DA RAQUETE: movimento vertical, estado "travada" e desenho 8-bit com canhao animado.
// A hitbox e criada no PongApp (bbox); aqui so o visual e o comportamento.
public class RaqueteComponent extends Component {

    // public: usadas pelo PongApp para posicionar raquetes e calcular rebotes
    public static final int LARGURA = 25;
    public static final int ALTURA = 100;
    // 10 px POR CHAMADA: o onKey chama moverCima/moverBaixo uma vez por quadro com a tecla apertada
    private static final double VEL_RAQUETE = 10;

    // Pixel art: cada "pixel" tem 5x5 px -> grade de 5 colunas x 20 linhas
    private static final int PIXEL = 5;
    private static final int COLUNAS = LARGURA / PIXEL;   // 5
    private static final int LINHAS = ALTURA / PIXEL;     // 20

    // Linhas 8 a 11 = regiao do canhao, no meio da raquete (mesma altura de onde sai a bola extra)
    private static final int CANO_INICIO = LINHAS / 2 - 2;
    private static final int CANO_FIM = LINHAS / 2 + 1;

    // Tempos da animacao (segundos)
    private static final double PERIODO_PISCA = 0.4;
    private static final double DURACAO_CLARAO = 0.15;

    private final int alturaTela;
    private final Color cor;
    // true = raquete da esquerda (canhao aponta para a direita); false = desenho espelhado
    private final boolean frenteParaDireita;

    // Ligado pelo power-up CONGELAR
    private boolean travada = false;

    // Guarda os retangulos do canhao para trocar a cor deles a cada quadro (animacao)
    private final List<Rectangle> nucleo = new ArrayList<>();   // boca brilhante
    private final List<Rectangle> baia = new ArrayList<>();     // fundo escuro em volta
    private Color corClara;
    private Color corEscura;
    private double tempo = 0;         // relogio interno da raquete (soma dos tpf)
    private double fimClarao = -1;    // instante em que o clarao do tiro acaba

    public RaqueteComponent(int alturaTela, Color cor, boolean frenteParaDireita) {
        this.alturaTela = alturaTela;
        this.cor = cor;
        this.frenteParaDireita = frenteParaDireita;
    }

    // Ao entrar no jogo, desenha a raquete e coloca na view da entidade
    @Override
    public void onAdded() {
        entity.getViewComponent().addChild(criarVisual());
    }

    // ANIMACAO DO CANHAO: so troca cores, nao recria nada
    @Override
    public void onUpdate(double tpf) {
        tempo += tpf;
        boolean clarao = tempo < fimClarao;
        // Divide o tempo em fatias de 0.4 s: fatia par = aceso, impar = apagado
        boolean acesa = ((int) (tempo / PERIODO_PISCA)) % 2 == 0;

        Color corNucleo = (clarao || acesa) ? Color.WHITE : corClara;
        Color corBaia = clarao ? cor : corEscura;
        for (Rectangle r : nucleo) {
            r.setFill(corNucleo);
        }
        for (Rectangle r : baia) {
            r.setFill(corBaia);
        }
    }

    // Chamado pelo PongApp no disparo: o clarao dura 0.15 s a partir de agora
    public void piscarTiro() {
        fimClarao = tempo + DURACAO_CLARAO;
    }

    // Monta a raquete quadradinho por quadradinho (Rectangles dentro de um Group)
    private Group criarVisual() {
        // interpolate: mistura a cor do jogador com branco (45%) ou preto (55%)
        corClara = cor.interpolate(Color.WHITE, 0.45);
        corEscura = cor.interpolate(Color.BLACK, 0.55);
        int frente = COLUNAS - 1;

        Group desenho = new Group();
        for (int linha = 0; linha < LINHAS; linha++) {
            // i = 0: coluna de tras; i = frente: coluna voltada para o campo
            for (int i = 0; i < COLUNAS; i++) {
                // Cano: linhas 8-11, duas colunas da frente. Boca: miolo do cano (linhas 9-10, coluna da frente)
                boolean noCano = linha >= CANO_INICIO && linha <= CANO_FIM && i >= frente - 1;
                boolean boca = noCano && i == frente && linha > CANO_INICIO && linha < CANO_FIM;

                if (boca) {
                    Rectangle p = pixel(linha, i, Color.WHITE);
                    nucleo.add(p);   // guardado para piscar no onUpdate
                    desenho.getChildren().add(p);
                } else if (noCano) {
                    Rectangle p = pixel(linha, i, corEscura);
                    baia.add(p);     // guardado para o clarao no onUpdate
                    desenho.getChildren().add(p);
                } else {
                    Color c = corPixel(linha, i, frente);
                    if (c != null) {   // null = canto cortado, nao desenha
                        desenho.getChildren().add(pixel(linha, i, c));
                    }
                }
            }
        }
        return desenho;
    }

    // Decide a cor de cada pixel do corpo (as regras sao testadas em ordem; a primeira que bate vence)
    private Color corPixel(int linha, int i, int frente) {
        boolean ponta = linha == 0 || linha == LINHAS - 1;
        // Cantos cortados -> visual arredondado
        if (ponta && (i == 0 || i == frente)) {
            return null;
        }
        // Topo claro, base escura -> relevo
        if (linha == 0) {
            return corClara;
        }
        if (linha == LINHAS - 1) {
            return corEscura;
        }
        // Linhas 4 e 15: divisorias que formam 3 paineis
        if ((linha == CANO_INICIO - 4 || linha == CANO_FIM + 4) && i >= 1 && i < frente) {
            return corEscura;
        }
        // Coluna de tras escura, segunda clara, resto na cor do jogador
        if (i == 0) {
            return corEscura;
        }
        if (i == 1) {
            return corClara;
        }
        return cor;
    }

    // Cria 1 quadrado. Raquete da direita: espelha a coluna (COLUNAS - 1 - i), mesmo desenho invertido
    private Rectangle pixel(int linha, int i, Color c) {
        int coluna = frenteParaDireita ? i : COLUNAS - 1 - i;
        Rectangle quadrado = new Rectangle(coluna * PIXEL, linha * PIXEL, PIXEL, PIXEL);
        quadrado.setFill(c);
        return quadrado;
    }

    // Chamado pelo PowerUpComponent. Opacidade 0.35 = feedback visual de "congelada"
    public void setTravada(boolean travada) {
        this.travada = travada;
        // Protecao: so mexe no visual se o componente ja estiver numa entidade
        if (entity != null) {
            entity.getViewComponent().setOpacity(travada ? 0.35 : 1.0);
        }
    }

    public void moverCima() {
        mover(-VEL_RAQUETE);   // Y cresce para baixo no JavaFX -> subir = Y negativo
    }

    public void moverBaixo() {
        mover(VEL_RAQUETE);
    }

    private void mover(double dy) {
        // Travada: ignora o comando
        if (travada) {
            return;
        }
        double novoY = entity.getY() + dy;
        // "Clamp": prende o Y entre 0 e (altura da tela - altura da raquete)
        novoY = Math.max(0, Math.min(alturaTela - ALTURA, novoY));
        entity.setY(novoY);
    }
}