############################################################################
#  ETAPA 1 - CRONÔMETRO  (no jogo real: atualizar_tempo_fase e desenhar_tempo,
#  em telas.s)
#
#  fase_tempo = quantos QUADROS faltam. Começa em TEMPO_FASE (90 s x 60) e
#  perde 1 a cada quadro. Para mostrar "m:ss":
#     segundos = (quadros + 59) / 60      (o +59 arredonda para cima: com
#                                          1 quadro sobrando ainda mostra 0:01)
#     minutos  = segundos / 60   (divu)
#     ss       = segundos % 60   (remu)  -> dezena = ss / 10, unidade = ss % 10
#  Cada dígito vira caractere somando '0' (tabela ASCII: '0' = 48).
#
#  Regras (iguais às do jogo):
#    - com o chefão derrotado (CH_MORRENDO) o tempo PARA
#    - na pergunta (a0 = 1) ele continua descontando, mas não reprova: se
#      zerar ali, reprova quando a pergunta fechar
#    - zerou: filminho (cena 2, "foi embora") e a fase recomeça
############################################################################

.data
.align 2
fase_tempo:       .word 0              # quadros que faltam
texto_tempo:      .space 8             # "m:ss" + 0

.text

# ---------------------------------------------------------------------------
# atualizar_tempo_fase: a0 = 1 na pergunta (só desconta), 0 no jogo
# ---------------------------------------------------------------------------
atualizar_tempo_fase:
    la   t0, chefe_estado              # chefão derrotado: o tempo para
    lw   t0, 0(t0)
    li   t1, CH_MORRENDO
    beq  t0, t1, atf_fim
    la   t0, fase_tempo
    lw   t1, 0(t0)
    blez t1, atf_zerou
    addi t1, t1, -1
    sw   t1, 0(t0)
    ret
atf_zerou:
    bnez a0, atf_fim                   # na pergunta: espera ela fechar
    li   a0, CENA_ANDA                 # "reprovou por falta": o quadrado vai embora
    li   a1, DEPOIS_REINICIA
    j    iniciar_cinema                # (tail: iniciar_cinema volta para quem nos chamou)
atf_fim:
    ret


# ---------------------------------------------------------------------------
# desenhar_tempo: "m:ss" no canto de cima, a0 = frame
#   Branco; cinza no último minuto; piscando nos últimos 10 s.
#   (no jogo: branco, amarelo e vermelho piscando)
# ---------------------------------------------------------------------------
desenhar_tempo:
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    mv   s1, a0

    la   t0, fase_tempo                # s2 = segundos (arredondando para cima)
    lw   t0, 0(t0)
    bgez t0, dte_pos
    li   t0, 0
dte_pos:
    addi t0, t0, 59
    li   t1, 60
    divu s2, t0, t1

    la   t0, texto_tempo               # monta "m:ss"
    divu t2, s2, t1                    # minutos
    addi t2, t2, '0'
    sb   t2, 0(t0)
    li   t2, ':'
    sb   t2, 1(t0)
    remu t2, s2, t1                    # segundos (0 a 59)
    li   t1, 10
    divu t3, t2, t1                    # dezena
    addi t3, t3, '0'
    sb   t3, 2(t0)
    remu t3, t2, t1                    # unidade
    addi t3, t3, '0'
    sb   t3, 3(t0)
    sb   zero, 4(t0)                   # fim do texto

    li   a5, BRANCO                    # escolhe a cor
    li   t0, 60
    bgt  s2, t0, dte_texto
    li   a5, CINZA
    li   t0, 10
    bgt  s2, t0, dte_texto
    la   t0, tempo                     # últimos 10 s: pisca
    lw   t0, 0(t0)
    andi t0, t0, 16                    # bit 4 do contador: muda a cada 16 quadros
    bnez t0, dte_fim                   #   (metade do tempo não desenha)
dte_texto:
    la   a0, texto_tempo
    li   a1, 8
    li   a2, 8
    li   a3, 2                         # escala 2: cada dígito tem 6 x 10 px
    mv   a4, s1
    call desenhar_texto
dte_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret
