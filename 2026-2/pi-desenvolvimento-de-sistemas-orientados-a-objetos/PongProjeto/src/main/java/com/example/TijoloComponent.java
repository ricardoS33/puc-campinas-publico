package com.example;

import java.util.ArrayList;
import java.util.List;

import static com.almasb.fxgl.dsl.FXGL.entityBuilder;
import com.almasb.fxgl.entity.Entity;
import com.almasb.fxgl.entity.component.Component;
import com.almasb.fxgl.entity.components.CollidableComponent;
import com.almasb.fxgl.physics.BoundingShape;
import com.almasb.fxgl.physics.HitBox;

import javafx.scene.paint.Color;
import javafx.scene.shape.Rectangle;
import javafx.scene.shape.StrokeType;

// COMPONENTE GERENCIADOR DOS TIJOLOS: cria a grade, guarda os vivos numa lista e avisa quando acabam.
// Fica numa entidade "vazia" (sem visual) criada no PongApp; cada tijolo e uma entidade separada.
public class TijoloComponent extends Component {

    // public: a BolaComponent usa para calcular o rebote
    public static final int LARGURA = 25;
    public static final int ALTURA = 28;
    private static final int ESPACO = 50;

    // 15 x 11 = 165 posicoes; sem a linha do meio -> 15 x 10 = 150 tijolos
    private static final int COLUNAS = 15;
    private static final int LINHAS = 11;
    // Linha 5 (a do meio) vazia: corredor livre para o saque no centro
    private static final int LINHA_VAZIA = 5;

    private final int larguraTela;
    private final int alturaTela;

    // Tijolos ainda vivos (List = interface; ArrayList = implementacao)
    private final List<Entity> tijolos = new ArrayList<>();
    // "Bandeira" para recriar a grade no proximo onUpdate (fora da colisao)
    private boolean precisaRegenerar = false;
    // Callback: acao definida pelo PongApp (abrir a tela de vencedor). Runnable = metodo sem parametro
    private Runnable aoDestruirTodos;

    public TijoloComponent(int larguraTela, int alturaTela) {
        this.larguraTela = larguraTela;
        this.alturaTela = alturaTela;
    }

    // Ao ser acoplado: cria a primeira grade
    @Override
    public void onAdded() {
        criarTijolos();
    }

    // Por que aqui e nao na colisao: criar entidades durante o tratamento da colisao pode gerar inconsistencia
    // Obs.: so e usado se ninguem definiu aoDestruirTodos (no jogo atual o PongApp sempre define)
    @Override
    public void onUpdate(double tpf) {
        if (precisaRegenerar) {
            precisaRegenerar = false;
            criarTijolos();
        }
    }

    private void criarTijolos() {
        // Tamanho total da grade = tijolos + espacos entre eles (n - 1 espacos)
        double larguraGrade = COLUNAS * LARGURA + (COLUNAS - 1) * ESPACO;   // 1075 px
        double alturaGrade = LINHAS * ALTURA + (LINHAS - 1) * ESPACO;       // 808 px
        // Centralizar: sobra da tela dividida por 2 -> inicioX = 422.5, inicioY = 136
        double inicioX = (larguraTela - larguraGrade) / 2.0;
        double inicioY = (alturaTela - alturaGrade) / 2.0;

        for (int linha = 0; linha < LINHAS; linha++) {
            if (linha == LINHA_VAZIA) {
                continue;   // pula so esta linha
            }
            for (int coluna = 0; coluna < COLUNAS; coluna++) {
                // Posicao = inicio + indice * (tamanho + espaco)
                double x = inicioX + coluna * (LARGURA + ESPACO);
                double y = inicioY + linha * (ALTURA + ESPACO);
                // HSB: matiz (0-360) muda 50 graus por linha -> arco-iris
                Color cor = Color.hsb(linha * 50, 0.8, 1.0);

                // Contorno OUTSIDE: fica por fora do retangulo, sem diminuir o tijolo
                Rectangle visual = new Rectangle(LARGURA, ALTURA, cor);
                visual.setStroke(Color.rgb(255, 255, 255, 0.75));
                visual.setStrokeWidth(1.5);
                visual.setStrokeType(StrokeType.OUTSIDE);

                // .view + .bbox separados (e nao viewWithBBox): a hitbox fica exatamente 25x28,
                // sem contar o contorno
                Entity tijolo = entityBuilder()
                        .type(PongApp.TipoEntidade.TIJOLO)
                        .at(x, y)
                        .view(visual)
                        .bbox(new HitBox(BoundingShape.box(LARGURA, ALTURA)))
                        .with(new CollidableComponent(true))
                        .buildAndAttach();

                tijolos.add(tijolo);
            }
        }
    }

    // Setter do callback (o PongApp passa this::mostrarTelaVencedor)
    public void setAoDestruirTodos(Runnable acao) {
        this.aoDestruirTodos = acao;
    }

    // Chamado pelo PongApp na colisao bola x tijolo
    public void destruir(Entity tijolo) {
        // remove() devolve false se o tijolo ja saiu da lista -> se duas bolas batem no mesmo
        // tijolo no mesmo quadro, ele nao e removido/contado duas vezes na lista
        if (tijolos.remove(tijolo)) {
            tijolo.removeFromWorld();
            // Lista vazia = ultimo tijolo: avisa o jogo (ou marca para recriar)
            if (tijolos.isEmpty()) {
                if (aoDestruirTodos != null) {
                    aoDestruirTodos.run();
                } else {
                    precisaRegenerar = true;
                }
            }
        }
    }
}