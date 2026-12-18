package com.example;

import com.almasb.fxgl.entity.Entity;
import com.almasb.fxgl.entity.component.Component;
import com.almasb.fxgl.physics.BoundingShape;
import com.almasb.fxgl.physics.HitBox;

import javafx.scene.shape.Circle;

// COMPONENTE DA BOLA: movimento, saque, rebotes e dono da bola.
// A mesma classe serve para a bola principal e para as bolas extras do canhao.
// Herda de Component (FXGL): o comportamento fica no componente, a entidade so "carrega" ele.
public class BolaComponent extends Component {

    // 480 px/s (= 8 px por quadro a 60 FPS). Por segundo porque e multiplicada pelo tpf
    private static final double VEL_PADRAO = 8 * 60;
    // Diametro PADRAO (constante); o tamanho atual fica no campo "tamanho"
    private static final int TAMANHO = 16;

    // Diametro atual: muda com os power-ups de bola menor/maior
    private double tamanho = TAMANHO;

    // Sentido em cada eixo: -1 ou 1 (a velocidade em si fica em velocidadeAtual)
    private int xVel;
    private int yVel;
    // Saque = metade de VEL_PADRAO; apos tocar numa raquete = VEL_PADRAO
    private double velocidadeAtual;

    // Dono da bola: 0 = ninguem (bola branca), 1 ou 2. Define quem pontua no tijolo
    private int ultimoJogador = 0;

    // Final: recebidas no construtor e nunca mudam
    private final int larguraTela;
    private final int alturaTela;

    // Construtor da bola principal: delega para o outro construtor (this(...))
    public BolaComponent(int larguraTela, int alturaTela) {
        this(larguraTela, alturaTela, true);
    }

    // Sobrecarga de construtor. Obs.: "principal" nao e guardado; so deixa explicito na chamada
    // do PongApp que a bola criada e extra (false)
    public BolaComponent(int larguraTela, int alturaTela, boolean principal) {
        this.larguraTela = larguraTela;
        this.alturaTela = alturaTela;
    }

    // BOLA EXTRA: posiciona e lanca reto (yVel = 0) para o lado do adversario, ja com dono
    public void lancar(double x, double y, int direcaoX, int jogador) {
        entity.setPosition(x, y);
        xVel = direcaoX;
        yVel = 0;
        velocidadeAtual = VEL_PADRAO;
        ultimoJogador = jogador;
    }

    // Chamado pelo FXGL quando o componente e acoplado a entidade
    // Obs.: as bolas extras tambem passam por aqui, mas logo depois o lancar() sobrescreve tudo
    @Override
    public void onAdded() {
        reiniciar();
    }

    // Chamado pelo FXGL a cada quadro. tpf = "time per frame" (segundos desde o quadro anterior)
    @Override
    public void onUpdate(double tpf) {
        // Deslocamento = sentido * velocidade (px/s) * tempo (s) -> mesma velocidade em qualquer FPS
        entity.translateX(xVel * velocidadeAtual * tpf);
        entity.translateY(yVel * velocidadeAtual * tpf);
        // Aqui NAO ha teste de borda: todos os rebotes vem do onCollisionBegin (PongApp.initPhysics)
    }

    // SAQUE: centraliza, sorteia a diagonal e zera o dono
    public void reiniciar() {
        // A posicao da entidade e o canto superior esquerdo -> subtrai meio tamanho para centralizar
        entity.setPosition(larguraTela / 2.0 - tamanho / 2.0, alturaTela / 2.0 - tamanho / 2.0);
        // Operador ternario: 50% de chance para cada sentido
        xVel = Math.random() < 0.5 ? -1 : 1;
        yVel = Math.random() < 0.5 ? -1 : 1;
        velocidadeAtual = VEL_PADRAO * 0.5;
        ultimoJogador = 0;
    }

    // POWER-UP DE TAMANHO: muda visual + hitbox mantendo o centro no lugar
    public void setTamanho(double novoTamanho) {
        // 1) guarda o centro, 2) troca o tamanho, 3) recalcula o canto a partir do centro
        double centroX = entity.getX() + tamanho / 2.0;
        double centroY = entity.getY() + tamanho / 2.0;
        tamanho = novoTamanho;
        entity.setPosition(centroX - tamanho / 2.0, centroY - tamanho / 2.0);

        // Visual: o Circle e o 1o filho da view. "instanceof Circle circulo" testa e ja faz o cast
        // (pattern matching, Java 16+)
        if (!entity.getViewComponent().getChildren().isEmpty()
                && entity.getViewComponent().getChildren().get(0) instanceof Circle circulo) {
            circulo.setRadius(tamanho / 2.0);
            circulo.setCenterX(tamanho / 2.0);
            circulo.setCenterY(tamanho / 2.0);
        }

        // Colisao: a hitbox NAO acompanha o visual sozinha -> apaga e cria outra do novo tamanho
        entity.getBoundingBoxComponent().clearHitBoxes();
        entity.getBoundingBoxComponent().addHitBox(new HitBox(BoundingShape.box(tamanho, tamanho)));
    }

    // Tamanho ATUAL (instancia). Usado nos rebotes e no rastro
    public double getTamanhoAtual() {
        return tamanho;
    }

    // REBOTE NA RAQUETE: tira a bola de dentro da raquete e inverte o X
    public void rebaterRaquete(double novoX, int novaDirecaoX) {
        // Por que reposicionar: se a bola continuasse sobreposta, poderia rebater varias vezes/ficar presa
        entity.setX(novoX);
        this.xVel = novaDirecaoX;
        // Fim do saque lento
        this.velocidadeAtual = VEL_PADRAO;
    }

    // REBOTE NO TETO/CHAO: recoloca dentro da tela e inverte o Y
    public void rebaterParede(double novoY, int novaDirecaoY) {
        entity.setY(novoY);
        this.yVel = novaDirecaoY;
    }

    // REBOTE NAS PAREDES LATERAIS (atras das raquetes): recoloca dentro da tela e inverte o X
    public void rebaterParedeLateral(double novoX, int novaDirecaoX) {
        entity.setX(novoX);
        this.xVel = novaDirecaoX;
    }

    // REBOTE NO TIJOLO: descobre o lado do impacto pela sobreposicao (AABB) entre bola e tijolo
    public void rebaterTijolo(Entity tijolo) {
        // Sobreposicao em cada eixo = min(bordas finais) - max(bordas iniciais)
        double invasaoX = Math.min(entity.getX() + tamanho, tijolo.getX() + TijoloComponent.LARGURA)
                - Math.max(entity.getX(), tijolo.getX());
        double invasaoY = Math.min(entity.getY() + tamanho, tijolo.getY() + TijoloComponent.ALTURA)
                - Math.max(entity.getY(), tijolo.getY());

        // Centros: dizem DE QUE LADO (esquerda/direita, cima/baixo) a bola esta
        double centroBolaX = entity.getX() + tamanho / 2.0;
        double centroBolaY = entity.getY() + tamanho / 2.0;
        double centroTijoloX = tijolo.getX() + TijoloComponent.LARGURA / 2.0;
        double centroTijoloY = tijolo.getY() + TijoloComponent.ALTURA / 2.0;

        // Regra: o eixo com MENOR invasao e o lado por onde a bola entrou
        if (invasaoX < invasaoY) {
            // Lateral: empurra para fora pelo lado mais proximo e inverte so o X
            if (centroBolaX < centroTijoloX) {
                entity.setX(tijolo.getX() - tamanho);
                xVel = -1;
            } else {
                entity.setX(tijolo.getX() + TijoloComponent.LARGURA);
                xVel = 1;
            }
        } else {
            // Topo/base: empurra para fora e inverte so o Y
            if (centroBolaY < centroTijoloY) {
                entity.setY(tijolo.getY() - tamanho);
                yVel = -1;
            } else {
                entity.setY(tijolo.getY() + TijoloComponent.ALTURA);
                yVel = 1;
            }
        }
    }

    // Getter/setter do dono (encapsulamento: o campo e private)
    public void setUltimoJogador(int jogador) {
        this.ultimoJogador = jogador;
    }

    public int getUltimoJogador() {
        return ultimoJogador;
    }

    // Static: tamanho PADRAO, nao depende de instancia (diferente de getTamanhoAtual)
    public static int getTamanho() {
        return TAMANHO;
    }
}