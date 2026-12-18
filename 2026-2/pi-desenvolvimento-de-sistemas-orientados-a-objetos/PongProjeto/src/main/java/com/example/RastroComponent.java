package com.example;

import static com.almasb.fxgl.dsl.FXGL.entityBuilder;

import com.almasb.fxgl.entity.component.Component;

import javafx.scene.paint.Color;
import javafx.scene.shape.Circle;

// COMPONENTE DO RASTRO (so na bola principal): a cada quadro cria uma "bolinha fantasma"
// na posicao da bola; cada fantasma desbota, encolhe e se remove sozinha.
public class RastroComponent extends Component {

    // Vida de cada fantasma: 0.25 s (~15 fantasmas vivos a 60 FPS). Menor = rastro mais curto
    private static final double DURACAO = 0.25;
    private static final double OPACIDADE_INICIAL = 0.55;

    @Override
    public void onUpdate(double tpf) {
        // Pega o BolaComponent da MESMA entidade (comunicacao entre componentes)
        BolaComponent bola = entity.getComponent(BolaComponent.class);

        // Switch como expressao (retorna valor). Cor = dono da bola; branco se ninguem
        Color cor = switch (bola.getUltimoJogador()) {
            case 1 -> PongApp.COR_JOGADOR1;
            case 2 -> PongApp.COR_JOGADOR2;
            default -> Color.WHITE;
        };

        // Tamanho ATUAL (acompanha os power-ups de tamanho)
        double raio = bola.getTamanhoAtual() / 2.0;
        Circle visual = new Circle(raio, raio, raio, cor);
        visual.setOpacity(OPACIDADE_INICIAL);

        // Entidade so visual: sem tipo e sem CollidableComponent -> nao participa de colisao
        // zIndex -10: desenhada atras da bola e dos tijolos
        entityBuilder()
                .at(entity.getX(), entity.getY())
                .view(visual)
                .zIndex(-10)
                .with(new PedacoRastro(visual))
                .buildAndAttach();
    }

    // Classe interna static: cada fantasma tem seu proprio cronometro
    // (static = nao precisa de uma instancia de RastroComponent)
    private static class PedacoRastro extends Component {
        private final Circle visual;
        private double tempo = 0;

        PedacoRastro(Circle visual) {
            this.visual = visual;
        }

        @Override
        public void onUpdate(double tpf) {
            tempo += tpf;
            // progresso vai de 0 (acabou de nascer) a 1 (fim da vida)
            double progresso = tempo / DURACAO;

            // Fim da vida: remove a entidade (evita acumular entidades)
            if (progresso >= 1) {
                entity.removeFromWorld();
                return;
            }

            // Opacidade 0.55 -> 0 e escala 100% -> 40%, ambas lineares
            visual.setOpacity(OPACIDADE_INICIAL * (1 - progresso));
            double escala = 1 - 0.6 * progresso;
            visual.setScaleX(escala);
            visual.setScaleY(escala);
        }
    }
}