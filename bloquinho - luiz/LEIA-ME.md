# Demo da Parte 1 — Motor do jogo e telas

Demonstração da minha parte do jogo **O Estudante da UNIFESP** (Pessoa 1: `main.s`, teclado, vídeo, texto, desenhos e telas).
O código do motor é o **mesmo do jogo original**; só o cenário, o jogador e os monstros foram trocados por blocos simples, para o motor aparecer sozinho.

## Como rodar

Dois cliques em `jogar.bat` (ou rode `fpgrars.exe` nesta pasta; ele lê o `fpgrars.toml`, que aponta para `src/main.s`).

## Controles

| Tecla | O que faz | O que mostra do motor |
|---|---|---|
| A / D ou setas | andar | tecla **segurada** (`teclas_agora`) |
| W / ESPAÇO / seta p/ cima | pulinho | tecla **nova** (`teclas_novas`): segurar não repete |
| **H** | mostra/esconde o painel do motor | variáveis do motor ao vivo |
| **B** | liga/desliga o double buffering | sem ele, a tela pisca enquanto é montada |
| **L** | câmera lenta (quadro de 250 ms) | dá para ver quadro a quadro |
| N | morrer | estado 5 → 6 (MORTE → GAME OVER) |
| C | concluir | estado 7 (CONCLUÍDA) |
| 4, 8, 9 | estados do jogo completo | mesma `tabela_estados`, outro endereço no `jalr` |
| ENTER | avança | — |
| ESC | sai | `ecall` 10 |

No canto de cima aparece sempre o estado atual ("ESTADO 3: JOGANDO").

## O painel do motor (tecla H)

- **quadro (tempo)**: quantas voltas o laço principal já deu
- **estado_jogo**: número da tela atual (posição na `tabela_estados`)
- **frame visível**: 0 ou 1 — fica trocando a cada quadro (double buffering)
- **double buffer (B)**: LIGADO / DESLIGADO
- **trabalho (ms)**: quanto o último quadro gastou trabalhando (medido com `csrr time`)
- **duração (L, ms)**: quanto cada quadro dura (16 normal, 250 lento)
- **camera_x**: pixel do mundo que está na borda esquerda da tela
- **teclas (bits)**: `teclas_agora` e `teclas_novas` em binário (o bit da direita é o 0 = ESQ)
- **luzes**: verde = tecla nova (acende 20 quadros), amarelo = segurada, cinza = solta

## Arquivos

| Arquivo | De onde veio |
|---|---|
| `src/main.s` | laço principal, double buffering e `preencher_frame` **iguais ao original**; constantes e variáveis da demo |
| `src/rotinas/teclado.s` | **original** (só a tabela de teclas mudou: B, L, H, N, C, 4, 8, 9) |
| `src/rotinas/video.s` | **original** (`desenhar_imagem`, `desenhar_mapa`, `desenhar_camada`, `copiar_fundo`) |
| `src/rotinas/texto.s` | **original** (fonte própria, UTF-8, sombra, retângulo, painel) |
| `src/rotinas/desenhos.s` | **original** (`montar_desenhos`: letras viram cores) |
| `src/rotinas/telas.s` | mesma estrutura do original (`mudar_estado`, `piscar`, um estado por tela), sem som e sem fases |
| `src/rotinas/demo.s` | **novo**: jogador-bloco, câmera, fundo em camadas (parallax) e o painel do motor |
| `src/dados/*` | fonte **original**; textos e gráficos (blocos) novos |

Todas as linhas de código estão comentadas. A fonte (`dados/fonte.s`) é só o desenho das letras e não tem comentário por linha.

## Roteiro sugerido para apresentar

1. Abrir: menu com o mundo passando (estado 0) → ENTER → explicação (1) → transição (2) → jogo (3).
2. Andar e pular. Apertar **H** e mostrar `teclas_agora` × `teclas_novas` e as luzes.
3. Mostrar `frame visível` trocando 0/1 e apertar **B**: a tela começa a piscar. Apertar B de novo.
4. Apertar **L**: tudo fica lento (o laço espera 250 ms por quadro). L de novo.
5. Apertar **4** / **8** / **9**: telas que, no jogo completo, são PERGUNTA, PORTA e CINEMA.
6. **N** (morte → game over → ENTER recomeça) e **C** (concluída → ENTER volta ao menu).
