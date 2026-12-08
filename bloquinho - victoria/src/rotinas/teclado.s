# Leitura das teclas seguradas e recém-apertadas pelo mapa do FPGRARS.

.data
.align 2
tabela_teclas:                          # scancode, máscara
    .word 30,T_ESQ, 75,T_ESQ, 105,T_ESQ
    .word 32,T_DIR, 77,T_DIR, 106,T_DIR
    .word 17,T_PULO, 57,T_PULO, 72,T_PULO, 103,T_PULO
    .word 1,T_ESC, 23,T_I, 36,T_J, 34,T_G, 47,T_V, 49,T_N, 19,T_R, 10,T_9
    .word 0,0
teclas_agora:      .word 0
teclas_antes:      .word 0
teclas_novas:      .word 0

.text
tecla_pressionada: # lê o bit que indica se uma tecla física está pressionada
    li   t0, MAPA_TECLAS
    srli t1, a0, 3                     # byte = scancode / 8
    add  t0, t0, t1
    lbu  t1, 0(t0)
    andi t2, a0, 7                     # bit  = scancode % 8
    srl  t1, t1, t2
    andi a0, t1, 1
    ret

# --------------------------------------------------------------------------
# ler_teclado: atualiza teclas_agora, teclas_novas e teclas_antes (1x por quadro)
# --------------------------------------------------------------------------
ler_teclado: # separa as teclas seguradas das que acabaram de ser apertadas
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)

    la   s1, tabela_teclas
    li   s2, 0                         # s2 = bits das teclas seguradas
lt_loop: # lê cada tecla e marca o comando correspondente quando ativo
    lw   a0, 0(s1)
    beqz a0, lt_fim
    call tecla_pressionada
    beqz a0, lt_prox
    lw   t0, 4(s1)
    or   s2, s2, t0
lt_prox: # avança para a próxima tecla da tabela
    addi s1, s1, 8
    j    lt_loop
lt_fim: # compara os dois quadros para identificar os toques novos
    la   t0, teclas_agora
    sw   s2, 0(t0)
    la   t1, teclas_antes
    lw   t2, 0(t1)                     # t2 = teclas do quadro anterior
    not  t3, t2
    and  t3, t3, s2                    # novas = agora E NÃO antes
    sw   s2, 0(t1)                     # antes = agora (para o próximo quadro)
    la   t0, teclas_novas
    sw   t3, 0(t0)
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret

tecla_segurada: # retorna 1 se o comando estiver pressionado agora
    la   t0, teclas_agora
    lw   t0, 0(t0)
    and  a0, a0, t0
    snez a0, a0
    ret

# a0 = bit  ->  a0 = 1 se a tecla acabou de ser apertada neste quadro
tecla_nova: # retorna 1 se o comando foi apertado neste quadro
    la   t0, teclas_novas
    lw   t0, 0(t0)
    and  a0, a0, t0
    snez a0, a0
    ret
