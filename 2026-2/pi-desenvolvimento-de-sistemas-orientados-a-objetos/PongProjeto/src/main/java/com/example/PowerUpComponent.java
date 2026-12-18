package com.example;

import java.util.Random;

import static com.almasb.fxgl.dsl.FXGL.entityBuilder;
import static com.almasb.fxgl.dsl.FXGL.onCollisionBegin;
import static com.almasb.fxgl.dsl.FXGL.texture;
import com.almasb.fxgl.entity.Entity;
import com.almasb.fxgl.entity.component.Component;
import com.almasb.fxgl.entity.components.CollidableComponent;

// COMPONENTE DOS POWER-UPS: sorteia o item, coloca no campo, trata a coleta e aplica/encerra o efeito.
// Fica acoplado na entidade da bola principal so para ter onAdded/onUpdate; ele gerencia o sistema todo.
public class PowerUpComponent extends Component {

    // Tipo de entidade do item. Enum proprio porque o item "pertence" a este componente
    // (o onCollisionBegin aceita qualquer enum como tipo)
    public enum TipoItem {
        POWERUP
    }

    // Enum com atributos: cada constante chama o construtor Tipo(sprite, precisaJogador)
    // precisaJogador = true -> efeito depende de um dono (nao vale para a bola branca)
    public enum Tipo {
        BOLA_MENOR("power1.png", false),
        BOLA_MAIOR("power2.png", false),
        DOBRO_PONTOS("power3.png", true),
        BLOQUEAR_INIMIGO("power4.png", true),
        TRAVAR_OPONENTE("power5.png", true);

        private final String sprite;
        private final boolean precisaJogador;

        // Construtor de enum e sempre privado
        Tipo(String sprite, boolean precisaJogador) {
            this.sprite = sprite;
            this.precisaJogador = precisaJogador;
        }

        // PongApp usa para desenhar o icone embaixo do placar
        public String getSprite() {
            return sprite;
        }
    }

    // Balanceamento (segundos / pixels)
    private static final double DURACAO_EFEITO = 4;      // quanto o efeito dura
    private static final double DURACAO_NO_CAMPO = 10;   // quanto o item espera ser pego
    private static final double INTERVALO_MIN = 4;       // espera minima ate o proximo item
    private static final double INTERVALO_MAX = 8;       // espera maxima ate o proximo item
    private static final double TAMANHO_ITEM = 100;      // lado do sprite no campo

    // Multiplicam o tamanho PADRAO da bola (16 px -> 8 px ou 80 px)
    private static final double FATOR_MENOR = 0.5;
    private static final double FATOR_MAIOR = 5.0;

    private final int larguraTela;
    private final int alturaTela;
    // Referencias recebidas no construtor: o componente atua direto na bola e nas raquetes
    private final BolaComponent bola;
    private final RaqueteComponent raquete1;
    private final RaqueteComponent raquete2;
    private final Random sorteio = new Random();

    // Estado do item no campo (so existe 1 por vez; null = nenhum)
    private Entity itemNoCampo;
    private double tempoNoCampo;
    private double tempoParaSurgir;

    // Estado do efeito (so 1 ativo por vez; null = nenhum)
    private Tipo efeitoAtivo;
    private int jogadorEfeito = 0;   // quem sofre/recebe o efeito
    private double tempoRestante;
    // Onde mostrar o icone: 1, 2 ou 0 (centro, bola branca pegou power-up de tamanho)
    private int jogadorIcone = 0;

    public PowerUpComponent(int larguraTela, int alturaTela, BolaComponent bola,
                            RaqueteComponent raquete1, RaqueteComponent raquete2) {
        this.larguraTela = larguraTela;
        this.alturaTela = alturaTela;
        this.bola = bola;
        this.raquete1 = raquete1;
        this.raquete2 = raquete2;
    }

    // Registra as colisoes do item (tambem via onCollisionBegin, como exige o projeto)
    @Override
    public void onAdded() {
        // BOLA x ITEM: o efeito vai para o dono da bola que bateu (vale para bolas extras tambem)
        onCollisionBegin(PongApp.TipoEntidade.BOLA, TipoItem.POWERUP, (b, item) -> {
            int jogador = b.getComponent(BolaComponent.class).getUltimoJogador();
            coletar(item, jogador);
        });

        // RAQUETE x ITEM: compara o componente para saber qual raquete foi (==: mesma referencia)
        onCollisionBegin(PongApp.TipoEntidade.RAQUETE, TipoItem.POWERUP, (r, item) -> {
            int jogador = r.getComponent(RaqueteComponent.class) == raquete1 ? 1 : 2;
            coletar(item, jogador);
        });

        agendarProximo();
    }

    // Cronometros feitos na mao com tpf: descontam o tempo a cada quadro
    @Override
    public void onUpdate(double tpf) {
        // 1) Conta o tempo do efeito ativo
        if (efeitoAtivo != null) {
            tempoRestante -= tpf;
            if (tempoRestante <= 0) {
                encerrarEfeito();
            }
        }

        // 2) Sem item: conta ate surgir. Com item: conta ate ele sumir sozinho
        if (itemNoCampo == null) {
            tempoParaSurgir -= tpf;
            if (tempoParaSurgir <= 0) {
                surgir();
            }
        } else {
            tempoNoCampo -= tpf;
            if (tempoNoCampo <= 0) {
                removerItem();
            }
        }
    }

    // Sorteia a espera entre 4 e 8 s: MIN + [0,1) * (MAX - MIN)
    private void agendarProximo() {
        tempoParaSurgir = INTERVALO_MIN + sorteio.nextDouble() * (INTERVALO_MAX - INTERVALO_MIN);
    }

    // Cria o item: tipo aleatorio, posicao aleatoria no miolo do campo
    private void surgir() {
        Tipo tipo = Tipo.values()[sorteio.nextInt(Tipo.values().length)];
        // X entre 30% e 70% da largura; Y entre 10% e 90% da altura (longe das raquetes)
        double x = larguraTela * (0.3 + sorteio.nextDouble() * 0.4);
        double y = alturaTela * (0.1 + sorteio.nextDouble() * 0.8);

        // viewWithBBox: a hitbox e gerada a partir do tamanho do sprite
        itemNoCampo = entityBuilder()
                .type(TipoItem.POWERUP)
                .at(x, y)
                .viewWithBBox(texture(tipo.sprite, TAMANHO_ITEM, TAMANHO_ITEM))
                .with(new CollidableComponent(true))
                .buildAndAttach();

        // Guarda o tipo DENTRO da entidade, para recuperar na coleta (getObject)
        itemNoCampo.setProperty("tipo", tipo);
        tempoNoCampo = DURACAO_NO_CAMPO;
    }

    // Tira o item do mundo e agenda o proximo
    private void removerItem() {
        itemNoCampo.removeFromWorld();
        itemNoCampo = null;
        agendarProximo();
    }

    private void coletar(Entity item, int jogador) {
        // Protecao: se duas colisoes acontecem no mesmo quadro, so a primeira conta
        if (item != itemNoCampo) {
            return;
        }
        Tipo tipo = item.getObject("tipo");

        // Bola branca (jogador 0) nao pega efeito que precisa de dono -> item continua no campo
        if (tipo.precisaJogador && jogador == 0) {
            return;
        }

        removerItem();
        aplicar(tipo, jogador);
    }

    private void aplicar(Tipo tipo, int jogador) {
        // Garante 1 efeito por vez: desfaz o anterior antes de aplicar o novo
        encerrarEfeito();
        efeitoAtivo = tipo;
        tempoRestante = DURACAO_EFEITO;

        int inimigo = (jogador == 1) ? 2 : 1;

        // Efeito ruim -> icone no placar de quem sofre; efeito bom -> de quem pegou
        if (tipo == Tipo.BLOQUEAR_INIMIGO || tipo == Tipo.TRAVAR_OPONENTE) {
            jogadorIcone = inimigo;
        } else {
            jogadorIcone = jogador;
        }

        // Switch com "->" (Java 14+): sem break, nao "cai" no proximo case
        switch (tipo) {
            // Tamanho: so na bola PRINCIPAL (referencia "bola"), nao nas extras
            case BOLA_MENOR -> bola.setTamanho(BolaComponent.getTamanho() * FATOR_MENOR);
            case BOLA_MAIOR -> bola.setTamanho(BolaComponent.getTamanho() * FATOR_MAIOR);
            // Dobro e bloqueio: so registram o jogador; o PongApp consulta nos getters la embaixo
            case DOBRO_PONTOS -> jogadorEfeito = jogador;
            case BLOQUEAR_INIMIGO -> jogadorEfeito = inimigo;
            // Congelar: trava a raquete do inimigo (RaqueteComponent ignora o movimento)
            case TRAVAR_OPONENTE -> {
                jogadorEfeito = inimigo;
                if (inimigo == 1) {
                    raquete1.setTravada(true);
                } else {
                    raquete2.setTravada(true);
                }
            }
        }
    }

    // Desfaz QUALQUER efeito (mais simples que desfazer so o ativo): tamanho padrao + raquetes livres
    private void encerrarEfeito() {
        if (efeitoAtivo != null) {
            bola.setTamanho(BolaComponent.getTamanho());
            raquete1.setTravada(false);
            raquete2.setTravada(false);
            efeitoAtivo = null;
            jogadorEfeito = 0;
            jogadorIcone = 0;
        }
    }

    // ----- Consultas usadas pelo PongApp (o estado fica encapsulado aqui) -----

    public Tipo getEfeitoAtivo() {
        return efeitoAtivo;
    }

    public int getJogadorIcone() {
        return jogadorIcone;
    }

    // 2 se o jogador esta com DOBRO_PONTOS, senao 1 (usado como multiplicador na soma do placar)
    public int getMultiplicadorPontos(int jogador) {
        if (efeitoAtivo == Tipo.DOBRO_PONTOS && jogador == jogadorEfeito) {
            return 2;
        }
        return 1;
    }

    // true se o jogador esta BLOQUEADO: a bola dele so rebate no tijolo, sem quebrar
    public boolean isBloqueadoDePontuar(int jogador) {
        return efeitoAtivo == Tipo.BLOQUEAR_INIMIGO && jogador == jogadorEfeito;
    }
}