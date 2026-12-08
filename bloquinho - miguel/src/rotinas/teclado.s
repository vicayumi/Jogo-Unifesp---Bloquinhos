# Leitura das teclas seguradas e recém-apertadas pelo mapa do FPGRARS.

.data
.align 2
teclas_agora:     .word 0              # teclas seguradas neste quadro
teclas_antes:     .word 0
teclas_novas:     .word 0              # teclas que ACABARAM de ser apertadas

# scancode, bit   (termina com 0, 0)
tabela_teclas:
.word SC_A, T_ESQ,   SC_D, T_DIR,   SC_W, T_PULO,   SC_ESPACO, T_PULO
.word SC_1, T_CENA1, SC_2, T_CENA2, SC_3, T_CENA3
.word SC_C, T_CERTO, SC_E, T_ERRADO, SC_ENTER, T_ENTER, SC_T, T_TEMPO, SC_ESC, T_ESC
.word 0, 0

.text
# ler_teclado: monta teclas_agora e teclas_novas (1 vez por quadro)
ler_teclado:
    la   t0, tabela_teclas
    li   t1, 0                         # t1 = bits das teclas seguradas
    li   t5, MAPA_TECLAS
lt_loop:
    lw   t2, 0(t0)                     # scancode
    beqz t2, lt_fim
    srli t3, t2, 3                     # byte = scancode / 8
    add  t3, t3, t5
    lbu  t3, 0(t3)
    andi t4, t2, 7                     # bit = scancode % 8
    srl  t3, t3, t4
    andi t3, t3, 1
    beqz t3, lt_prox
    lw   t4, 4(t0)
    or   t1, t1, t4
lt_prox:
    addi t0, t0, 8
    j    lt_loop
lt_fim:
    la   t0, teclas_agora
    sw   t1, 0(t0)
    la   t0, teclas_antes
    lw   t2, 0(t0)
    sw   t1, 0(t0)                     # antes = agora (para o próximo quadro)
    not  t2, t2
    and  t2, t2, t1                    # novas = agora E NÃO antes
    la   t0, teclas_novas
    sw   t2, 0(t0)
    ret

# tecla_nova: a0 = bit (T_*)  ->  a0 = 1 se a tecla acabou de ser apertada
tecla_nova:
    la   t0, teclas_novas
    lw   t0, 0(t0)
    and  a0, a0, t0
    snez a0, a0
    ret
