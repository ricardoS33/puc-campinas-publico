# Pong com tijolos (Java + FXGL)

Versão do **Pong** com tijolos no meio da tela que dão pontos ao serem quebrados, power-ups, rastro da bola, tela inicial, tela de vencedor, música e efeitos sonoros.

| Classe | Papel |
|---|---|
| `PongApp` | Aplicação principal: inicialização, física, placar e regras |
| `BolaComponent` / `RaqueteComponent` | Movimento da bola e das raquetes |
| `TijoloComponent` | Tijolos quebráveis que dão pontos |
| `PowerUpComponent` / `RastroComponent` | Power-ups e rastro visual da bola |
| `TelaInicialScene` / `TelaVencedorScene` | Menus de início e de fim de jogo |

Para rodar (Java 25 + Maven): `mvn compile exec:java` nesta pasta — ou abra o `pom.xml` na IDE e execute `PongApp`.

> A música de fundo não foi incluída no repositório; coloque um arquivo em `src/main/resources/assets/music/musica.mp3` antes de rodar.

## Integrantes

- Rafael Malagueta Ricci
- Ricardo Sanches
