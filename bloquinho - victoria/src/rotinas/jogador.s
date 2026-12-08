# Estado do estudante, movimento em 1/16 de pixel, pulo, dano e morte.

.data
.align 2
# R repõe o estado físico e deixa os modos I/J/G como estão.
jogador_x:          .word 0
jogador_y:          .word 0
jogador_vy:         .word 0
jogador_frac_x:     .word 0
jogador_frac_y:     .word 0
jogador_invuln:     .word 0
jogador_empurrao:   .word 0
jogador_empurrao_dir: .word 0
jogador_no_chao:    .word 0
chao_timer:         .word 0
pulo_buffer:        .word 0
arena_ativa:        .word 0
estado_jogo:        .word 0
jogador_vidas:      .word 0
fim_estado_jogador:

.text
reiniciar: # recomeça a sala com a posição inicial e três vidas
    la   t0, jogador_x
    la   t1, fim_estado_jogador
reiniciar_zerar: # limpa o estado anterior do estudante e da arena
    sw   zero, 0(t0)
    addi t0, t0, 4
    bltu t0, t1, reiniciar_zerar
    la   t0, jogador_x
    li   t1, 8
    sw   t1, 0(t0)
    la   t0, jogador_y
    li   t1, 164                       # pés exatamente acima do chão em y=192
    sw   t1, 0(t0)
    la   t0, jogador_vidas
    li   t1, VIDAS_INICIAIS
    sw   t1, 0(t0)
    tail limpar_particulas

# ===== Física do estudante =====

atualizar_jogador: # calcula o movimento, aplica o pulo e testa o apoio
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    la   t0, jogador_invuln
    lw   t1, 0(t0)
    beqz t1, aj_direcao
    addi t1, t1, -1
    sw   t1, 0(t0)

    # 1) Direita (+1) menos esquerda (1). Durante o empurrão, ignora as duas.
aj_direcao: # usa o empurrão no lugar das teclas enquanto ele durar
    la   t0, jogador_empurrao
    lw   t1, 0(t0)
    beqz t1, aj_teclas
    addi t1, t1, -1
    sw   t1, 0(t0)
    la   t0, jogador_empurrao_dir
    lw   s1, 0(t0)
    li   s2, VEL_EMPURRAO
    j    aj_mover_x
aj_teclas: # usa direita menos esquerda para decidir o sentido
    la   t0, teclas_agora
    lw   t0, 0(t0)
    andi t1, t0, T_DIR
    srli t1, t1, 1
    andi t0, t0, T_ESQ
    sub  s1, t1, t0
    li   s2, VEL_ANDAR
    # ---- 2) horizontal: resto += direção * velocidade; anda a parte inteira ----
aj_mover_x: # descarta o resto horizontal quando o estudante para
    la   t0, jogador_frac_x
    bnez s1, aj_x_soma
    sw   zero, 0(t0)                   # parado: zera o resto
    j    aj_gravidade
aj_x_soma: # transforma a velocidade em pixels e guarda a fração
    lw   t1, 0(t0)
    mul  t2, s1, s2
    add  t1, t1, t2
    srai s3, t1, 4                     # s3 = pixels inteiros a andar (com sinal)
    slli t2, s3, 4
    sub  t1, t1, t2                    # o que sobra fica para o próximo quadro
    sw   t1, 0(t0)
aj_x_loop: # anda um pixel em X por vez e para se bater
    beqz s3, aj_gravidade
    mv   a0, s1
    call mover_x_um_pixel
    bnez a0, aj_x_bateu
    sub  s3, s3, s1                    # um pixel a menos para andar
    j    aj_x_loop
aj_x_bateu: # descarta o resto horizontal para não acumular na parede
    la   t0, jogador_frac_x
    sw   zero, 0(t0)

    # ---- 3) gravidade ----
aj_gravidade: # acelera a queda e freia mais a subida sem o botão de pulo
    la   t0, jogador_vy
    lw   t1, 0(t0)
    addi t1, t1, GRAVIDADE
    bgez t1, aj_vy_limite              # subindo sem segurar o pulo: freia mais
    li   a0, T_PULO
    call tecla_segurada
    la   t0, jogador_vy
    lw   t1, 0(t0)
    addi t1, t1, GRAVIDADE
    bnez a0, aj_vy_limite
    addi t1, t1, GRAVIDADE_SOLTO
aj_vy_limite: # impede que a queda passe de 7 pixels por quadro
    li   t2, VEL_QUEDA_MAX
    ble  t1, t2, aj_vy_ok
    mv   t1, t2
aj_vy_ok: # guarda a velocidade vertical para o movimento em Y
    sw   t1, 0(t0)

    # ---- 4) pulo (com buffer e tempo do coiote) ----
    la   t0, pulo_buffer
    lw   t1, 0(t0)
    blez t1, aj_pb_novo
    addi t1, t1, -1
aj_pb_novo: # renova o pedido de pulo quando detecta um toque novo
    sw   t1, 0(t0)
    li   a0, T_PULO
    call tecla_nova
    beqz a0, aj_pulo_testa
    la   t0, pulo_buffer
    li   t1, PULO_BUFFER
    sw   t1, 0(t0)
aj_pulo_testa: # pula se há pedido e o tempo do coiote ou o modo J permitem
    la   t0, pulo_buffer
    lw   t1, 0(t0)
    blez t1, aj_mover_y                # nenhum pulo pedido
    la   t0, debug_pulo_infinito       # atalho de teste J: pula até no ar (debug.s)
    lw   t0, 0(t0)
    bnez t0, aj_pula
    la   t0, chao_timer
    lw   t1, 0(t0)
    li   t2, PULO_COYOTE
    bgt  t1, t2, aj_mover_y            # faz tempo que saiu do chão
aj_pula: # impulsiona o estudante para cima e limpa o pedido
    li   t1, FORCA_PULO
    neg  t1, t1
    la   t0, jogador_vy
    sw   t1, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    la   t0, pulo_buffer
    sw   zero, 0(t0)
    la   t0, chao_timer
    li   t1, 99                        # pulo já consumido
    sw   t1, 0(t0)

    # ---- 5) vertical: resto += vy; anda a parte inteira ----
aj_mover_y: # calcula os pixels a mover em Y e guarda o resto
    la   t0, jogador_no_chao
    sw   zero, 0(t0)
    la   t0, jogador_frac_y
    lw   t1, 0(t0)
    la   t2, jogador_vy
    lw   t2, 0(t2)
    add  t1, t1, t2
    srai s3, t1, 4                     # s3 = pixels inteiros (com sinal)
    slli t2, s3, 4
    sub  t1, t1, t2
    sw   t1, 0(t0)
    li   s2, 1                         # s2 = direção (+1 desce, -1 sobe)
    bgez s3, aj_y_loop
    li   s2, -1
aj_y_loop: # move um pixel em Y por vez e para se bater
    beqz s3, aj_chao
    mv   a0, s2
    call mover_y_um_pixel              # a0 = 1 se bateu em algo
    bnez a0, aj_chao
    sub  s3, s3, s2
    j    aj_y_loop

    # ---- 6) está no chão? (olha o pixel logo abaixo dos pés) ----
aj_chao: # procura piso logo abaixo dos pés e verifica se é perigoso
    la   t0, jogador_vy
    lw   t1, 0(t0)
    bltz t1, aj_no_ar                  # subindo: não está no chão
    la   t0, jogador_x
    lw   a0, 0(t0)
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, HIT_Y1
    addi a1, a1, 1
    call linha_bate
    beqz a0, aj_no_ar
    la   t0, jogador_no_chao
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, jogador_vy
    sw   zero, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    la   t0, chao_timer
    sw   zero, 0(t0)
    call verificar_perigo              # pisou em espinhos / curto-circuito?
    j    aj_fim
aj_no_ar: # incrementa o contador usado no tempo do coiote
    la   t0, chao_timer
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
aj_fim: # recupera os registradores e volta ao laço do jogo
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret

# ===== Dano e morte =====
# Dano: -1 vida, 90 quadros de proteção (~1,5 s) e empurrão se houve contato.
dano_jogador: # tira uma vida se o estudante estiver sem proteção
    la   t0, debug_invencivel          # atalho de teste I: invencível (debug.s)
    lw   t0, 0(t0)
    bnez t0, dj_nada
    la   t0, jogador_invuln
    lw   t1, 0(t0)
    bnez t1, dj_nada
    addi sp, sp, -8
    sw   ra, 0(sp)
    li   t1, INVULN_QUADROS
    sw   t1, 0(t0)
    la   t0, jogador_vidas
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    bnez t1, dj_empurra
    call iniciar_morte                 # acabaram as vidas
    j    dj_fim
dj_empurra: # afasta o estudante do golpe e dá um impulso para cima
    beqz a0, dj_fim
    la   t0, jogador_empurrao_dir
    sw   a0, 0(t0)
    la   t0, jogador_empurrao
    li   t1, EMPURRAO_QUADROS
    sw   t1, 0(t0)
    la   t0, jogador_vy                # pulinho para trás
    li   t1, QUIQUE_DANO
    sub  t1, zero, t1
    sw   t1, 0(t0)
dj_fim: # gera as partículas e retorna 1 para indicar dano
    call explodir
    li   a0, 1
    lw   ra, 0(sp)
    addi sp, sp, 8
    ret
dj_nada: # retorna 0 porque a invencibilidade bloqueou o dano
    li   a0, 0
    ret

# Espinhos e curto-circuito: duas amostras um pouco para dentro dos pés.
# O bloco sempre faz quicar, mesmo quando os corações estão protegidos.
verificar_perigo: # testa se os dois pontos sob os pés tocam algum perigo
    addi sp, sp, -4
    sw   ra, 0(sp)
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, HIT_X0
    addi a0, a0, 3
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, HIT_Y1
    addi a1, a1, 1
    call ponto_perigo
    bnez a0, vp_machuca
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, HIT_X1
    addi a0, a0, -3
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, HIT_Y1
    addi a1, a1, 1
    call ponto_perigo
    beqz a0, vp_fim
vp_machuca: # pede dano e faz o estudante quicar se ele continuar vivo
    li   a0, 0                         # sem empurrão para o lado
    call dano_jogador
    la   t0, estado_jogo               # morreu: a animação de morte cuida do resto
    lw   t0, 0(t0)
    li   t1, ESTADO_JOGANDO
    bne  t0, t1, vp_fim
    la   t0, jogador_vy                # quica para cima (mesmo piscando)
    li   t1, QUIQUE_PISAO
    sub  t1, zero, t1
    sw   t1, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    la   t0, jogador_no_chao
    sw   zero, 0(t0)
    la   t0, chao_timer
    li   t1, 99                        # (não vale pular de novo no ar)
    sw   t1, 0(t0)
vp_fim: # encerra o teste de espinhos e curto-circuito
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

iniciar_morte: # ativa a morte e dá o impulso inicial da animação
    la   t0, estado_jogo
    li   t1, ESTADO_MORTE
    sw   t1, 0(t0)
    la   t0, jogador_invuln
    sw   zero, 0(t0)
    la   t0, jogador_vy
    li   t1, MORTE_SALTO
    neg  t1, t1
    sw   t1, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    ret

# Salta e cai atravessando o chão até sair da tela.
mover_morte: # faz o estudante subir e cair através do chão
    la   t0, jogador_vy
    lw   t1, 0(t0)
    addi t1, t1, GRAVIDADE
    sw   t1, 0(t0)
    la   t0, jogador_frac_y
    lw   t2, 0(t0)
    add  t2, t2, t1
    srai t1, t2, 4
    andi t2, t2, 15
    sw   t2, 0(t0)
    la   t0, jogador_y
    lw   t2, 0(t0)
    add  t2, t2, t1
    sw   t2, 0(t0)
    li   t1, ALTURA_TELA
    blt  t2, t1, mm_fim
    la   t0, estado_jogo
    li   t1, ESTADO_FIM
    sw   t1, 0(t0)
mm_fim: # retorna ao laço após atualizar a queda
    ret
