############################################################################
#  EMPRESTADO DAS OUTRAS PARTES - versões mínimas, só para o minijogo rodar.
#  NÃO é a sua parte: no jogo de verdade isto é muito mais completo.
#
#    Pessoa 2 (estudante): atualizar_jogador, encosta_no_jogador, dano_jogador
#    Pessoa 3 (mundo):     reiniciar_fase, concluir_fase, verificar_arena,
#                          verificar_bandeira, desenhar_cenario
#    Pessoa 4 (perguntas): iniciar_pergunta, estado_pergunta
#
#  O DANO de verdade (corações, invencibilidade, empurrão, morte) é da
#  Pessoa 2, então aqui NÃO tem dano: dano_jogador só CONTA quantas vezes o
#  estudante foi atingido (o número embaixo, à esquerda) e faz o quadrado
#  piscar vazado. Serve só para você ver que o projétil acertou.
############################################################################

.data
.align 2
jogador_x:        .word JOG_X0
jogador_y:        .word JOG_Y0
jogador_vy:       .word 0              # px por quadro (sem fração, para simplificar)
jogador_no_chao:  .word 1
jogador_flash:    .word 0              # quadros que ainda aparece vazado
jogador_atingido: .word 0              # quantas vezes foi atingido (teste)
bandeira_usada:   .word 0
texto_placar:     .space 4
texto_pergunta:   .string "?"
texto_c_ou_e:     .string "C/E"
.align 2

.text

# ======================= Pessoa 2 (simplificado) ===========================

# atualizar_jogador: anda com A/D, pula com W/ESPAÇO, cai com gravidade
atualizar_jogador:
    la   t0, teclas_agora
    lw   t2, 0(t0)                     # t2 = teclas seguradas
    la   t0, jogador_x
    lw   t1, 0(t0)
    li   t4, JOG_VEL
    andi t3, t2, T_ESQ
    beqz t3, aj_dir
    sub  t1, t1, t4
aj_dir:
    andi t3, t2, T_DIR
    beqz t3, aj_lim
    add  t1, t1, t4
aj_lim:
    bgez t1, aj_lim2                   # não sai da tela
    li   t1, 0
aj_lim2:
    li   t3, JOG_X_MAX
    ble  t1, t3, aj_x
    mv   t1, t3
aj_x:
    sw   t1, 0(t0)

    la   t0, jogador_no_chao           # pulo (só do chão)
    lw   t3, 0(t0)
    beqz t3, aj_cai
    andi t3, t2, T_PULO
    beqz t3, aj_cai
    la   t3, jogador_vy
    li   t4, FORCA_PULO
    sw   t4, 0(t3)
aj_cai:
    la   t0, jogador_vy                # gravidade
    lw   t1, 0(t0)
    addi t1, t1, GRAVIDADE
    la   t3, jogador_y
    lw   t4, 0(t3)
    add  t4, t4, t1
    la   t5, jogador_no_chao
    li   t6, JOG_Y0
    blt  t4, t6, aj_ar
    mv   t4, t6                        # chegou no chão
    li   t1, 0
    li   t6, 1
    sw   t6, 0(t5)
    j    aj_y
aj_ar:
    sw   zero, 0(t5)
aj_y:
    sw   t1, 0(t0)
    sw   t4, 0(t3)

    la   t0, jogador_flash             # conta o pisca
    lw   t1, 0(t0)
    blez t1, aj_fim
    addi t1, t1, -1
    sw   t1, 0(t0)
aj_fim:
    ret

# encosta_no_jogador: caixa [a0, a2) x [a1, a3)  ->  a0 = 1 se encosta no estudante
#   Duas caixas NÃO se encostam se uma está toda à esquerda, à direita,
#   acima ou abaixo da outra (4 comparações).
encosta_no_jogador:
    la   t0, jogador_x
    lw   t1, 0(t0)
    addi t2, t1, JOG_TAM
    bge  a0, t2, enc_nao               # caixa toda à direita
    ble  a2, t1, enc_nao               # caixa toda à esquerda
    la   t0, jogador_y
    lw   t1, 0(t0)
    addi t2, t1, JOG_TAM
    bge  a1, t2, enc_nao               # caixa toda abaixo
    ble  a3, t1, enc_nao               # caixa toda acima
    li   a0, 1
    ret
enc_nao:
    li   a0, 0
    ret

# dano_jogador: SEM DANO (é da Pessoa 2). Só conta e pisca, para testar.
dano_jogador:
    la   t0, jogador_atingido
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    la   t0, jogador_flash
    li   t1, 12
    sw   t1, 0(t0)
    ret

# desenhar_jogador: a0 = frame   (vazado enquanto pisca)
desenhar_jogador:
    mv   a4, a0
    la   t0, jogador_x
    lw   a0, 0(t0)
    la   t0, jogador_y
    lw   a1, 0(t0)
    li   a2, JOG_TAM
    li   a3, 0
    la   t0, jogador_flash
    lw   t0, 0(t0)
    blez t0, dj_cor
    li   a3, 1
dj_cor:
    li   a5, BRANCO
    j    desenhar_caixa                # (tail)

# desenhar_placar: quantas vezes foi atingido (00 a 99), embaixo à esquerda
desenhar_placar:
    mv   a4, a0
    la   t0, jogador_atingido
    lw   t1, 0(t0)
    li   t2, 100
    remu t1, t1, t2
    li   t2, 10
    la   t0, texto_placar
    divu t3, t1, t2
    addi t3, t3, '0'
    sb   t3, 0(t0)
    remu t3, t1, t2
    addi t3, t3, '0'
    sb   t3, 1(t0)
    sb   zero, 2(t0)
    la   a0, texto_placar
    li   a1, 8
    li   a2, 216
    li   a3, 2
    li   a5, BRANCO
    j    desenhar_texto                # (tail)


# ======================= Pessoa 3 (simplificado) ===========================

# reiniciar_fase: estudante no começo, bandeira de pé, cronômetro cheio
reiniciar_fase:
    addi sp, sp, -4
    sw   ra, 0(sp)
    la   t0, jogador_x
    li   t1, JOG_X0
    sw   t1, 0(t0)
    la   t0, jogador_y
    li   t1, JOG_Y0
    sw   t1, 0(t0)
    la   t0, jogador_vy
    sw   zero, 0(t0)
    la   t0, jogador_flash
    sw   zero, 0(t0)
    la   t0, jogador_atingido
    sw   zero, 0(t0)
    la   t0, bandeira_usada
    sw   zero, 0(t0)
    la   t0, fase_tempo
    li   t1, TEMPO_FASE
    sw   t1, 0(t0)
    la   t0, estado_jogo
    li   t1, ESTADO_JOGO
    sw   t1, 0(t0)
    call chefe_reiniciar
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

# concluir_fase: venceu o chefão -> próximo (1 -> 2 -> 3 -> 1)
concluir_fase:
    la   t0, chefe_fase
    lw   t1, 0(t0)
    addi t1, t1, 1
    li   t2, NUM_CHEFES
    ble  t1, t2, cf_guarda
    li   t1, 1
cf_guarda:
    sw   t1, 0(t0)
    j    reiniciar_fase                # (tail)

# verificar_arena: passou de ARENA_X e não tem chefão -> ele aparece
verificar_arena:
    la   t0, chefe_estado
    lw   t0, 0(t0)
    bnez t0, va_fim
    la   t0, jogador_x
    lw   t0, 0(t0)
    li   t1, ARENA_X
    blt  t0, t1, va_fim
    j    chefe_iniciar                 # (tail)
va_fim:
    ret

# verificar_bandeira: passou da bandeira -> filminho (a0 = 1 se começou)
verificar_bandeira:
    la   t0, bandeira_usada
    lw   t1, 0(t0)
    bnez t1, vb_nao
    la   t2, jogador_x
    lw   t2, 0(t2)
    li   t3, BANDEIRA_X
    ble  t2, t3, vb_nao
    li   t1, 1
    sw   t1, 0(t0)
    addi sp, sp, -4
    sw   ra, 0(sp)
    li   a0, BANDEIRA_CENA
    li   a1, DEPOIS_VOLTA
    call iniciar_cinema
    lw   ra, 0(sp)
    addi sp, sp, 4
    li   a0, 1
    ret
vb_nao:
    li   a0, 0
    ret

# desenhar_cenario: a plataforma e a bandeira (abaixada depois de usada)
desenhar_cenario:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    li   a0, 0                         # plataforma
    li   a1, CHAO_Y
    li   a2, LARGURA_TELA
    li   a3, PLAT_ALT
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_retangulo
    li   a0, BANDEIRA_X                # mastro
    li   a1, 168
    li   a2, 2
    li   a3, 32
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_retangulo
    li   a1, 168                       # pano: no alto, ou embaixo se já passou
    la   t0, bandeira_usada
    lw   t0, 0(t0)
    beqz t0, dcn_pano
    li   a1, 190
dcn_pano:
    li   a0, 98
    li   a2, 12
    li   a3, 8
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_retangulo
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# ======================= Pessoa 4 (simplificado) ===========================

# iniciar_pergunta: troca para a tela de pergunta
iniciar_pergunta:
    la   t0, estado_jogo
    li   t1, ESTADO_PERGUNTA
    sw   t1, 0(t0)
    ret

# estado_pergunta: o jogo congelado + uma caixa "?"; C = certo, E = errado
estado_pergunta:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    li   a0, 1
    call atualizar_tempo_fase          # o cronômetro continua (sem reprovar)
    call desenhar_jogo
    mv   s1, a0
    li   a0, 100                       # caixa preta com borda
    li   a1, 70
    li   a2, 120
    li   a3, 90
    mv   a4, s1
    li   a5, PRETO
    call desenhar_retangulo
    li   a0, 100
    li   a1, 70
    li   a2, 120
    li   a3, 90
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_moldura
    la   a0, texto_pergunta            # "?" grande
    li   a1, 151
    li   a2, 82
    li   a3, 6
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_texto
    la   a0, texto_c_ou_e              # "C/E"
    li   a1, 149
    li   a2, 132
    li   a3, 2
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_texto
    call mostrar_frame

    li   a0, T_CERTO
    call tecla_nova
    bnez a0, ep_responde               # a0 = 1: acertou
    li   a0, T_ERRADO
    call tecla_nova
    beqz a0, ep_fim
    li   a0, 0                         # errou
ep_responde:
    la   t0, estado_jogo               # volta ao jogo ANTES de avisar o chefão
    li   t1, ESTADO_JOGO               #   (se ele morrer, chefe_resposta troca
    sw   t1, 0(t0)                     #    para o filminho)
    call chefe_resposta
ep_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret
