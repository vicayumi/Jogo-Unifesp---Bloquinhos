# Demo AOC — Pessoa 2 | RISC-V / FPGRARS
# Abra a pasta da demo no VS Code e pressione Ctrl+Shift+B.

# Constantes compartilhadas e laço principal.
.eqv LARGURA_TELA 320
.eqv ALTURA_TELA 240
.eqv VIDEO_FRAME0 0xFF000000
.eqv SELETOR_FRAME 0xFF200604
.eqv MAPA_TECLAS 0xFF200520
.eqv ARENA_X 256
.eqv CAIXA_X0 288
.eqv CAIXA_Y0 178
.eqv CAIXA_X1 299
.eqv CAIXA_Y1 191
.eqv ESTADO_JOGANDO 0
.eqv ESTADO_MORTE 1
.eqv ESTADO_FIM 2
.eqv T_ESQ 1
.eqv T_DIR 2
.eqv T_PULO 4
.eqv T_ESC 8
.eqv T_I 16
.eqv T_J 32
.eqv T_G 64
.eqv T_V 128
.eqv T_N 256
.eqv T_R 512
.eqv T_9 1024
.eqv VEL_ANDAR        22
.eqv VEL_EMPURRAO     28
.eqv GRAVIDADE        9
.eqv GRAVIDADE_SOLTO  9
.eqv VEL_QUEDA_MAX    112
.eqv FORCA_PULO       124
.eqv PULO_BUFFER      6
.eqv PULO_COYOTE      5
.eqv QUIQUE_PISAO     96
.eqv QUIQUE_DANO      64
.eqv MORTE_SALTO      104
.eqv VIDAS_INICIAIS   3
.eqv INVULN_QUADROS   90
.eqv EMPURRAO_QUADROS 10
.eqv HIT_X0           2
.eqv HIT_X1           13
.eqv HIT_Y0           0
.eqv HIT_Y1           27
.eqv HIT_MEIO         13

.text
main: # inicia a partida e repete o ciclo de cada quadro
    call reiniciar
quadro: # lê as teclas, executa os atalhos e escolhe o estado
    csrr s8, time
    call ler_teclado
    li   a0, T_ESC
    call tecla_segurada
    bnez a0, sair
    call atalhos_debug
    la   t0, estado_jogo
    lw   t0, 0(t0)
    beqz t0, quadro_jogando
    li   t1, ESTADO_MORTE
    bne  t0, t1, quadro_desenhar
    call mover_morte
    j    quadro_desenhar
quadro_jogando: # move o estudante e verifica se ele tocou a caixa
    call atualizar_jogador
    call verificar_contato
quadro_desenhar: # move as partículas e atualiza a imagem do jogo
    call atualizar_particulas
    call desenhar
quadro_espera: # aguarda o restante dos 17 ms de cada quadro
    csrr t0, time
    sub  t0, t0, s8
    li   t1, 17
    bltu t0, t1, quadro_espera
    j    quadro
sair: # pede ao simulador para fechar o jogo
    li   a7, 10
    ecall

.include "dados/mapa.s"
.include "rotinas/jogador.s"
.include "rotinas/colisao.s"
.include "rotinas/efeitos.s"
.include "rotinas/teclado.s"
.include "rotinas/debug.s"
.include "rotinas/video.s"
