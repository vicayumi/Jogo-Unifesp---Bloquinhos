############################################################################
#  ETAPA 5 - O FILMINHO  (no jogo real: rotinas/cinema.s)
#
#  O filminho é um ESTADO do jogo (ESTADO_CINEMA): enquanto ele passa, o
#  mundo não é atualizado (a ação "congela") e só o cin_timer anda.
#  Tudo é decidido olhando em que quadro da LINHA DO TEMPO estamos:
#
#     quadro   0 ..  16   a faixa de cinema (branca) abre a partir do meio,
#                         com o jogo congelado atrás
#             16 .. 160   a cena: o ator (quadrado preto) faz a sua animação
#            160 .. 166   clarão: a tela inteira branca
#            166 .. 180   a faixa fecha; no fim volta para o jogo
#     ENTER pula para o fim (depois de meio segundo).
#
#  iniciar_cinema escolhe QUAL cena (como o jogo escolhe pelo morte_causa):
#     CENA_PULA  1  o quadrado pulando     (tecla 1; vitória sobre o chefão)
#     CENA_ANDA  2  o quadrado andando     (tecla 2; o tempo acabou)
#     CENA_GIRA  3  o quadrado girando     (tecla 3; a bandeira)
#  e o que acontece DEPOIS (cin_depois): voltar ao jogo ou recomeçar a fase.
############################################################################

.data
.align 2
cinema_tipo:      .word 0              # qual cena (CENA_*)
cin_depois:       .word 0              # DEPOIS_VOLTA ou DEPOIS_REINICIA
cin_timer:        .word 0              # quadro da linha do tempo
cin_x:            .word 0              # o ator
cin_y:            .word 0
cin_vy:           .word 0              # cena do pulo: velocidade (px por quadro)
cin_resto:        .word 0              # cena andando: fração de pixel (1/16)
cin_angulo:       .word 0              # cena girando: 0 a 7 (passos de 11,25 graus)

# rotina que anima o ator em cada quadro da cena (índice = CENA_*)
tabela_cenas:     .word 0, cena_pula, cena_anda, cena_gira

# cos e sen x 128 de 0; 11,25; 22,5; ... 78,75 graus. Um quadrado gira
# "igual" a cada 90 graus, então 8 passos já dão a volta completa.
tabela_cos:       .byte 128, 126, 118, 106, 91, 71, 49, 25
tabela_sen:       .byte 0, 25, 49, 71, 91, 106, 118, 126
.align 2

.text

# ---------------------------------------------------------------------------
# iniciar_cinema: a0 = cena (CENA_*)   a1 = depois (DEPOIS_*)
# ---------------------------------------------------------------------------
iniciar_cinema:
    la   t0, cinema_tipo
    sw   a0, 0(t0)
    la   t0, cin_depois
    sw   a1, 0(t0)
    la   t0, cin_timer
    sw   zero, 0(t0)
    la   t0, estado_jogo
    li   t1, ESTADO_CINEMA
    sw   t1, 0(t0)
    la   t0, cin_vy                    # zera o ator
    sw   zero, 0(t0)
    la   t0, cin_resto
    sw   zero, 0(t0)
    la   t0, cin_angulo
    sw   zero, 0(t0)

    li   t1, CENA_ANDA                 # posição inicial depende da cena
    beq  a0, t1, ic_anda
    li   t1, CENA_GIRA
    beq  a0, t1, ic_gira
    li   t1, 148                       # PULA: no meio, em pé no palco
    li   t2, CIN_ATOR_Y
    j    ic_guarda
ic_anda:
    li   t1, -24                       # ANDA: começa fora da tela, à esquerda
    li   t2, CIN_ATOR_Y
    j    ic_guarda
ic_gira:
    li   t1, 160                       # GIRA: (x, y) é o CENTRO do quadrado
    li   t2, CIN_MEIO
ic_guarda:
    la   t0, cin_x
    sw   t1, 0(t0)
    la   t0, cin_y
    sw   t2, 0(t0)
    ret


# ---------------------------------------------------------------------------
# estado_cinema: um quadro do filminho
# ---------------------------------------------------------------------------
estado_cinema:
    addi sp, sp, -4
    sw   ra, 0(sp)

    li   a0, T_ENTER                   # ENTER pula (depois de meio segundo)
    call tecla_nova
    beqz a0, ec_conta
    la   t0, cin_timer
    lw   t1, 0(t0)
    li   t2, CIN_PULA_ENTER
    blt  t1, t2, ec_conta
    li   t1, CIN_FIM
    sw   t1, 0(t0)

ec_conta:
    la   t0, cin_timer                 # anda a linha do tempo
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    li   t2, CIN_FIM
    bge  t1, t2, ec_acabou

    li   t2, CIN_ABRE                  # está na parte da cena?
    blt  t1, t2, ec_desenha
    li   t2, CIN_CLARAO
    bge  t1, t2, ec_desenha
    la   t0, cinema_tipo               # chama a rotina da cena (tabela + jalr)
    lw   t0, 0(t0)
    slli t0, t0, 2
    la   t1, tabela_cenas
    add  t1, t1, t0
    lw   t1, 0(t1)
    jalr ra, t1, 0

ec_desenha:
    call desenhar_cinema
    call mostrar_frame
    j    ec_fim

ec_acabou:                             # fim: volta ao jogo (ou recomeça a fase)
    la   t0, estado_jogo
    li   t1, ESTADO_JOGO
    sw   t1, 0(t0)
    la   t0, cin_depois
    lw   t0, 0(t0)
    beqz t0, ec_fim
    call reiniciar_fase                # emprestado.s
ec_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# ---------------------------------------------------------------------------
# As 3 cenas: cada uma mexe no ator UM quadro e volta
# ---------------------------------------------------------------------------

# cena_pula: gravidade de 1 px/quadro; ao tocar o palco, pula de novo
cena_pula:
    la   t0, cin_vy
    lw   t1, 0(t0)
    addi t1, t1, 1                     # vy += gravidade
    la   t2, cin_y
    lw   t3, 0(t2)
    add  t3, t3, t1                    # y += vy
    li   t4, CIN_ATOR_Y
    blt  t3, t4, cp_guarda
    mv   t3, t4                        # tocou o palco: pula de novo
    li   t1, CIN_PULO
cp_guarda:
    sw   t1, 0(t0)
    sw   t3, 0(t2)
    ret

# cena_anda: 38/16 px por quadro (fração de pixel) e um "passinho" de 2 px
cena_anda:
    la   t0, cin_resto
    lw   t1, 0(t0)
    addi t1, t1, CIN_VEL_ANDA          # resto += velocidade (x16)
    srai t2, t1, 4                     # pixels inteiros
    andi t1, t1, 15                    # sobra
    sw   t1, 0(t0)
    la   t0, cin_x
    lw   t1, 0(t0)
    add  t1, t1, t2
    li   t3, LARGURA_TELA              # saiu pela direita: volta pela esquerda
    blt  t1, t3, ca_x
    li   t1, -24
ca_x:
    sw   t1, 0(t0)
    la   t0, cin_timer                 # sobe 2 px a cada 8 quadros (o passo)
    lw   t1, 0(t0)
    srli t1, t1, 3
    andi t1, t1, 1
    slli t1, t1, 1
    li   t2, CIN_ATOR_Y
    sub  t2, t2, t1
    la   t0, cin_y
    sw   t2, 0(t0)
    ret

# cena_gira: um passo de 11,25 graus a cada 4 quadros
cena_gira:
    la   t0, cin_timer
    lw   t1, 0(t0)
    srli t1, t1, 2
    andi t1, t1, 7
    la   t0, cin_angulo
    sw   t1, 0(t0)
    ret


# ---------------------------------------------------------------------------
# desenhar_cinema: desenha o quadro atual da linha do tempo
# ---------------------------------------------------------------------------
desenhar_cinema:
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    la   t0, cin_timer
    lw   s2, 0(t0)                     # s2 = quadro

    li   t1, CIN_CLARAO                # clarão: tudo branco
    blt  s2, t1, dcin_jogo
    li   t1, CIN_FECHA
    bge  s2, t1, dcin_jogo
    call frame_escondido
    li   a1, BRANCO
    call preencher_frame
    j    dcin_fim

dcin_jogo:
    call desenhar_jogo                 # o jogo congelado, atrás
    mv   s1, a0                        # s1 = frame

    # meia altura da faixa: abrindo = quadro x 5; fechando = (180 - quadro) x 5
    mv   t0, s2
    li   t1, CIN_CLARAO
    blt  s2, t1, dcin_altura
    li   t0, CIN_FIM
    sub  t0, t0, s2
dcin_altura:
    li   t1, CIN_VEL_FAIXA
    mul  t0, t0, t1
    li   t1, CIN_MEIA_ALT
    ble  t0, t1, dcin_faixa
    mv   t0, t1
dcin_faixa:
    li   a0, 0                         # faixa branca: y = CIN_MEIO - h, altura 2h
    li   a1, CIN_MEIO
    sub  a1, a1, t0
    li   a2, LARGURA_TELA
    slli a3, t0, 1
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_retangulo

    li   t1, CIN_ABRE                  # o ator só aparece na parte da cena
    blt  s2, t1, dcin_fim
    li   t1, CIN_CLARAO
    bge  s2, t1, dcin_fim

    li   a0, 0                         # o palco: linha preta
    li   a1, CIN_PALCO
    li   a2, LARGURA_TELA
    li   a3, 2
    mv   a4, s1
    li   a5, PRETO
    call desenhar_retangulo

    la   t0, cin_x
    lw   a0, 0(t0)
    la   t0, cin_y
    lw   a1, 0(t0)
    mv   a4, s1
    li   a5, PRETO
    la   t0, cinema_tipo
    lw   t0, 0(t0)
    li   t1, CENA_GIRA
    beq  t0, t1, dcin_girado
    li   a2, CIN_ATOR                  # pula / anda: quadrado reto
    li   a3, CIN_ATOR
    call desenhar_retangulo
    j    dcin_fim
dcin_girado:
    li   a2, CIN_GIRA_MEIO
    la   t0, cin_angulo
    lw   a3, 0(t0)
    call desenhar_quadrado_girado
dcin_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# ---------------------------------------------------------------------------
# desenhar_quadrado_girado: a0 = centro x   a1 = centro y   a2 = meio lado (h)
#                           a3 = ângulo (0 a 7)   a4 = frame   a5 = cor
#
#  Ideia: para cada pixel (dx, dy) em volta do centro, GIRAMOS O PONTO AO
#  CONTRÁRIO e vemos se ele cai dentro do quadrado parado:
#      u =  dx.cos + dy.sen          v = dy.cos - dx.sen      (tudo x 128)
#      pinta se |u| <= h.128  e  |v| <= h.128
#  O quadrado girado cabe num quadrado de raio R = h + h/2 (> h x 1,414).
#  (Sem recorte na tela: use só com o centro longe das bordas.)
# ---------------------------------------------------------------------------
desenhar_quadrado_girado:
    la   t0, tabela_cos
    add  t0, t0, a3
    lbu  a6, 0(t0)                     # a6 = cos x 128
    la   t0, tabela_sen
    add  t0, t0, a3
    lbu  a7, 0(t0)                     # a7 = sen x 128
    srli t6, a2, 1
    add  t6, t6, a2                    # t6 = R = h + h/2
    slli a2, a2, 7                     # a2 = h x 128 (o limite)
    neg  t1, t6                        # t1 = dy = -R
dqg_linha:
    neg  t2, t6                        # t2 = dx = -R
dqg_coluna:
    mul  t3, t2, a6                    # u = dx.cos + dy.sen
    mul  t4, t1, a7
    add  t3, t3, t4
    bgez t3, dqg_u
    neg  t3, t3
dqg_u:
    bgt  t3, a2, dqg_prox              # |u| > h: fora
    mul  t3, t1, a6                    # v = dy.cos - dx.sen
    mul  t4, t2, a7
    sub  t3, t3, t4
    bgez t3, dqg_v
    neg  t3, t3
dqg_v:
    bgt  t3, a2, dqg_prox              # |v| > h: fora
    add  t3, a1, t1                    # pinta (cx + dx, cy + dy)
    li   t4, LARGURA_TELA
    mul  t3, t3, t4
    add  t3, t3, a0
    add  t3, t3, t2
    add  t3, t3, a4
    sb   a5, 0(t3)
dqg_prox:
    addi t2, t2, 1
    ble  t2, t6, dqg_coluna
    addi t1, t1, 1
    ble  t1, t6, dqg_linha
    ret
