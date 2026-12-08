# Demo AOC — Pessoa 3 | RISC-V / FPGRARS
# Rode o jogar.bat (ou abra src/main.s no FPGRARS).

# Constantes compartilhadas e laço principal.
.eqv LARGURA_TELA   320
.eqv ALTURA_TELA    240
.eqv TAMANHO_TELA   76800            # 320 * 240 pixels, 1 byte cada
.eqv VIDEO_FRAME0   0xFF000000       # frame 0 (o frame 1 fica 0x100000 depois)
.eqv SELETOR_FRAME  0xFF200604       # qual frame aparece na janela (0 ou 1)
.eqv MAPA_TECLAS    0xFF200520       # 1 bit por tecla, indexado pelo scancode
.eqv MS_POR_QUADRO  16               # ~60 quadros por segundo
.eqv TAM_BLOCO      16               # cada letra do mapa = um bloco de 16 x 16

# campos do registro de cada fase (veja dados/fases.s)
.eqv F_MAPA         0
.eqv F_INICIO_X     4
.eqv F_COR_CEU      8
.eqv F_NOTA         12
.eqv F_CENARIO      16
.eqv F_PROXIMA      20

# scancodes (iguais no Windows e no Linux)
.eqv SC_ESC         1
.eqv SC_1           2
.eqv SC_2           3
.eqv SC_A           30
.eqv SC_D           32

# jogador (bloquinho)
.eqv JOGADOR_LARG   12
.eqv JOGADOR_ALT    24
.eqv VEL_JOGADOR    2                # pixels por quadro

# cores: 1 byte no formato BBGGGRRR (2 bits azul, 3 verde, 3 vermelho)
.eqv COR_CEU            0xE8
.eqv COR_JOGADOR        0xA7
.eqv COR_BLOCO          0x1C         # marrom-esverdeado
.eqv COR_MONTANHA_LONGE 0xA4
.eqv COR_MONTANHA_PERTO 0x62
.eqv COR_NUVEM          0xFF
.eqv COR_SOL            0x3F
.eqv COR_PREDIO_LONGE   0x52
.eqv COR_PREDIO_PERTO   0x49
.eqv COR_POSTE          0x00
.eqv COR_BANDEIRA       0x38

.data
.align 2
quadro_inicio:  .word 0              # relógio no começo do quadro (ms)

.text
main: # carrega a primeira fase
    la a0, fase_1
    call carregar_fase

loop_jogo: # marca o início do quadro e verifica o ESC
    csrr t0, time                    # relógio em ms (sem ecall)
    la   t1, quadro_inicio
    sw   t0, 0(t1)

    li   a0, SC_ESC                  # ESC sai
    call tecla_pressionada
    beqz a0, lj_atualiza
    li   a7, 10
    ecall

lj_atualiza: # troca de fase, move o jogador e a câmera
    call ler_troca_de_fase

    call mover_jogador
    call verificar_meta
    call atualizar_camera

    call frame_escondido             # desenha no frame escondido...
    mv   s0, a0
    la t0, fase_atual                # céu com a cor da fase
    lw t0, 0(t0)
    lw a1, F_COR_CEU(t0)
    call preencher_frame
    mv   a0, s0                      # cenário da fase (parallax)
    la t0, fase_atual
    lw t0, 0(t0)
    lw t0, F_CENARIO(t0)
    jalr ra, t0, 0
    mv a0, s0
    call desenhar_mapa
    mv   a0, s0
    call desenhar_meta
    mv a0, s0
    call desenhar_jogador
    call mostrar_frame               # ...e depois mostra (a tela não pisca)

lj_espera: # espera completar 16 ms
    csrr t0, time
    la   t1, quadro_inicio
    lw   t1, 0(t1)
    sub  t0, t0, t1
    li   t1, MS_POR_QUADRO
    blt  t0, t1, lj_espera
    j    loop_jogo

.include "dados/mapas.s"
.include "dados/fases.s"
.include "rotinas/mapa.s"
.include "rotinas/camera.s"
.include "rotinas/fases.s"
.include "rotinas/cenario.s"
.include "rotinas/jogador.s"
.include "rotinas/teclado.s"
.include "rotinas/video.s"
