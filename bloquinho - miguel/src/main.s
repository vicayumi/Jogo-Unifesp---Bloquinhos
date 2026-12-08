############################################################################
#  Demo AOC — Pessoa 5 | RISC-V / FPGRARS
#  Chefão, projéteis, filminho e cronômetro. Rode o jogar.bat.
#
#  Controles:
#    A / D = andar          W ou ESPAÇO = pular
#    1 / 2 / 3 = passa a cena 1 (pulando), 2 (andando), 3 (girando)
#    C / E = na pergunta do chefão: resposta Certa / Errada
#    T = deixa só 5 s no cronômetro (teste)
#    ENTER = pula o filminho          ESC = sair
#
#  Arquivos:
#    constantes.s           todas as .eqv
#    main.s                 laço de 60 quadros e estados do jogo
#    dados/fonte.s          fonte 3 x 5 dos números e letras
#    rotinas/teclado.s      leitura das teclas
#    rotinas/video.s        frames, retângulos e texto
#    rotinas/cronometro.s   cronômetro m:ss
#    rotinas/chefe.s        chefão guiado por dados + máquina de estados
#    rotinas/projeteis.s    vetor de projéteis e ataque em leque
#    rotinas/cinema.s       o filminho (3 cenas numa linha do tempo)
#    rotinas/emprestado.s   versões mínimas das partes dos outros
############################################################################

.include "constantes.s"

.data
.align 2
estado_jogo:      .word ESTADO_JOGO
tempo:            .word 0              # quadros desde que o jogo abriu
quadro_inicio:    .word 0              # relógio (ms) no começo do quadro

# uma rotina por estado: chamada com jalr (o número do estado é o índice)
tabela_estados:   .word estado_jogando, estado_pergunta, estado_cinema

.text
main:
    call reiniciar_fase                # (emprestado.s)

# ---------------------------------------------------------------------------
# O laço do jogo: 1 volta = 1 quadro (16 ms). Tudo o que "demora" no jogo
# é um contador de quadros: 60 quadros = 1 segundo.
# ---------------------------------------------------------------------------
loop_jogo:
    csrr t0, time                      # relógio em ms (sem ecall)
    la   t1, quadro_inicio
    sw   t0, 0(t1)

    call ler_teclado
    la   t0, teclas_agora              # ESC sai
    lw   t0, 0(t0)
    andi t0, t0, T_ESC
    beqz t0, lj_tempo
    li   a7, 10
    ecall
lj_tempo:
    la   t0, tempo
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)

    la   t0, estado_jogo               # chama a rotina do estado atual
    lw   t1, 0(t0)
    slli t1, t1, 2                     # estado x 4 (cada endereço é uma word)
    la   t0, tabela_estados
    add  t0, t0, t1
    lw   t0, 0(t0)
    jalr ra, t0, 0

lj_espera:                             # espera completar os 16 ms
    csrr t0, time
    la   t1, quadro_inicio
    lw   t1, 0(t1)
    sub  t0, t0, t1
    li   t1, MS_POR_QUADRO
    blt  t0, t1, lj_espera
    j    loop_jogo


# ---------------------------------------------------------------------------
# estado_jogando: um quadro do jogo normal
# ---------------------------------------------------------------------------
estado_jogando:
    addi sp, sp, -4
    sw   ra, 0(sp)

    # teclas 1, 2 e 3: passam as cenas (teste)
    li   a0, T_CENA1
    call tecla_nova
    beqz a0, ej_c2
    li   a0, CENA_PULA
    j    ej_cena
ej_c2:
    li   a0, T_CENA2
    call tecla_nova
    beqz a0, ej_c3
    li   a0, CENA_ANDA
    j    ej_cena
ej_c3:
    li   a0, T_CENA3
    call tecla_nova
    beqz a0, ej_t
    li   a0, CENA_GIRA
ej_cena:
    li   a1, DEPOIS_VOLTA
    call iniciar_cinema
    j    ej_fim

ej_t:                                  # T: só 5 s no cronômetro (teste)
    li   a0, T_TEMPO
    call tecla_nova
    beqz a0, ej_mundo
    la   t0, fase_tempo
    li   t1, 300
    sw   t1, 0(t0)

ej_mundo:
    call atualizar_jogador             # (emprestado.s)
    call verificar_bandeira            # passou da bandeira? filminho
    bnez a0, ej_fim                    #   (começou: este quadro acaba aqui)
    call verificar_arena               # passou da metade? o chefão aparece
    call atualizar_chefe               # chefe.s
    call atualizar_projeteis           # projeteis.s
    li   a0, 0
    call atualizar_tempo_fase          # cronometro.s (a0 = 0: pode reprovar)
    call desenhar_jogo
    call mostrar_frame
ej_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# ---------------------------------------------------------------------------
# desenhar_jogo: desenha o jogo inteiro (sem mexer em nada) no frame escondido
#   -> a0 = esse frame (quem chamou ainda pode desenhar por cima)
# ---------------------------------------------------------------------------
desenhar_jogo:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    call frame_escondido
    mv   s1, a0
    li   a1, PRETO
    call preencher_frame
    mv   a0, s1
    call desenhar_cenario              # emprestado.s
    mv   a0, s1
    call desenhar_chefe                # chefe.s
    mv   a0, s1
    call desenhar_projeteis            # projeteis.s
    mv   a0, s1
    call desenhar_jogador              # emprestado.s
    mv   a0, s1
    call desenhar_tempo                # cronometro.s
    mv   a0, s1
    call desenhar_hud_chefe            # chefe.s
    mv   a0, s1
    call desenhar_placar               # emprestado.s
    mv   a0, s1
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret

.include "dados/fonte.s"
.include "rotinas/teclado.s"
.include "rotinas/video.s"
.include "rotinas/cronometro.s"
.include "rotinas/chefe.s"
.include "rotinas/projeteis.s"
.include "rotinas/cinema.s"
.include "rotinas/emprestado.s"
