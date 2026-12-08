############################################################################
#  ETAPA 3 - PROJÉTEIS E ATAQUE EM LEQUE  (no jogo real: em chefes.s)
#
#  VETOR DE STRUCTS: "projeteis" são 12 vagas de 32 bytes cada (.space 384).
#  Andar no vetor = somar TAM_PROJ (32) ao ponteiro. Campos:
#     +0 x   +4 y   (pixels)
#     +8 vy  +12 resto de y   (vy em 1/16 de pixel por quadro)
#     +16 ativo (0 = vaga livre)
#     +20 vx +24 resto de x   (vx em 1/16 de pixel por quadro)
#     +28 estilo (0 = cheio, 1 = vazado)
#
#  FRAÇÃO DE PIXEL (a mesma técnica do estudante): a velocidade é guardada
#  x16. A cada quadro:  resto += v;  anda = resto >> 4 (srai: divide por 16
#  arredondando para baixo, funciona com negativo);  resto -= anda << 4.
#  Assim uma velocidade de 7/16 px anda 0,0,1,0,0,1... e fica suave.
#
#  LEQUE: com n projéteis, o i-ésimo (i = 0..n-1) sai com
#       vx = (2i - (n - 1)) x CB_ABERTURA
#    n = 1:  0                       (reto)
#    n = 2: -1, +1    (x abertura)   (um para cada lado)
#    n = 3: -2, 0, +2 (x abertura)   (esquerda, reto, direita)
############################################################################

.data
.align 2
projeteis:        .space 384           # MAX_PROJ x TAM_PROJ = 12 x 32

.text

# limpar_projeteis: todas as vagas ficam livres
limpar_projeteis:
    la   t0, projeteis
    li   t1, MAX_PROJ
lpj_loop:
    sw   zero, P_ATIVO(t0)
    addi t0, t0, TAM_PROJ
    addi t1, t1, -1
    bnez t1, lpj_loop
    ret


# ---------------------------------------------------------------------------
# lancar_projetil: cria um projétil caindo a partir de (a0, a1)
#   a2 = vx (1/16 px por quadro; 0 = cai reto)   a3 = estilo
#   Procura a primeira vaga livre; se não tiver nenhuma, não lança.
# ---------------------------------------------------------------------------
lancar_projetil:
    la   t0, projeteis
    li   t1, MAX_PROJ
lp_procura:
    lw   t2, P_ATIVO(t0)
    beqz t2, lp_achou
    addi t0, t0, TAM_PROJ
    addi t1, t1, -1
    bnez t1, lp_procura
    ret                                # vetor cheio
lp_achou:
    sw   a0, P_X(t0)
    sw   a1, P_Y(t0)
    li   t2, PROJ_VY0
    sw   t2, P_VY(t0)
    sw   zero, P_RESTO_Y(t0)
    li   t2, 1
    sw   t2, P_ATIVO(t0)
    sw   a2, P_VX(t0)
    sw   zero, P_RESTO_X(t0)
    sw   a3, P_ESTILO(t0)
    ret


# ---------------------------------------------------------------------------
# chefe_atacar: lança CB_TIROS projéteis em leque, do meio de baixo do chefão
#   Os estilos alternam entre CB_PROJ e CB_PROJ2 pela paridade de
#   (ataques + i): no chefão 3 sai cheio, vazado, cheio... e no próximo
#   ataque começa pelo outro.
# ---------------------------------------------------------------------------
chefe_atacar:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    la   t0, chefe_dados
    lw   s1, 0(t0)                     # s1 = registro
    lw   s3, CB_TIROS(s1)              # s3 = n
    li   s2, 0                         # s2 = i
    la   t0, chefe_ataques             # conta os ataques
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
cat_loop:
    bge  s2, s3, cat_fim
    slli a2, s2, 1                     # vx = (2i - (n - 1)) x abertura
    sub  a2, a2, s3                    #    = (2i - n + 1) x abertura
    addi a2, a2, 1
    lw   t0, CB_ABERTURA(s1)
    mul  a2, a2, t0
    lw   a3, CB_PROJ(s1)               # estilo: alterna entre os dois
    la   t0, chefe_ataques
    lw   t0, 0(t0)
    add  t0, t0, s2
    andi t0, t0, 1
    beqz t0, cat_pos
    lw   a3, CB_PROJ2(s1)
cat_pos:
    lw   t0, CB_TAM(s1)                # x = chefe_x + lado/2 - 4
    srli t0, t0, 1
    addi t0, t0, -4
    la   t1, chefe_x
    lw   a0, 0(t1)
    add  a0, a0, t0
    lw   t0, CB_TAM(s1)                # y = chefe_y + lado - 8
    addi t0, t0, -8
    la   t1, chefe_y
    lw   a1, 0(t1)
    add  a1, a1, t0
    call lancar_projetil               # (usa só t0..t2: s1..s3 continuam valendo)
    addi s2, s2, 1
    j    cat_loop
cat_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# ---------------------------------------------------------------------------
# atualizar_projeteis: caem (gravidade) e andam de lado; somem na
#   plataforma ou fora da tela; se encostam no estudante, somem e dão "dano"
# ---------------------------------------------------------------------------
atualizar_projeteis:
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    la   s1, projeteis                 # s1 = projétil atual
    li   s2, MAX_PROJ                  # s2 = quantos faltam
apj_loop:
    lw   t0, P_ATIVO(s1)
    beqz t0, apj_prox

    lw   t1, P_VY(s1)                  # vy += gravidade (até o máximo)
    addi t1, t1, PROJ_GRAV
    li   t2, PROJ_VY_MAX
    ble  t1, t2, apj_vy
    mv   t1, t2
apj_vy:
    sw   t1, P_VY(s1)
    lw   t2, P_RESTO_Y(s1)             # y: resto += vy; anda a parte inteira
    add  t2, t2, t1
    srai t3, t2, 4                     # t3 = pixels inteiros
    slli t4, t3, 4
    sub  t2, t2, t4                    # sobra (0..15) fica guardada
    sw   t2, P_RESTO_Y(s1)
    lw   t2, P_Y(s1)
    add  t2, t2, t3
    sw   t2, P_Y(s1)

    lw   t1, P_VX(s1)                  # x: a mesma coisa com vx
    lw   t2, P_RESTO_X(s1)
    add  t2, t2, t1
    srai t3, t2, 4
    slli t4, t3, 4
    sub  t2, t2, t4
    sw   t2, P_RESTO_X(s1)
    lw   t2, P_X(s1)
    add  t2, t2, t3
    sw   t2, P_X(s1)

    lw   t1, P_Y(s1)                   # bateu na plataforma?
    addi t1, t1, PROJ_LADO
    li   t2, CHAO_Y
    bge  t1, t2, apj_some
    lw   t1, P_X(s1)                   # saiu da tela pelos lados?
    li   t2, -8
    ble  t1, t2, apj_some
    li   t2, LARGURA_TELA
    bge  t1, t2, apj_some

    lw   a0, P_X(s1)                   # encostou no estudante?
    lw   a1, P_Y(s1)
    addi a2, a0, PROJ_LADO
    addi a3, a1, PROJ_LADO
    call encosta_no_jogador            # emprestado.s (no jogo: Pessoa 2)
    beqz a0, apj_prox
    sw   zero, P_ATIVO(s1)
    li   a0, 0
    call dano_jogador                  # emprestado.s (no jogo: Pessoa 2)
    j    apj_prox
apj_some:
    sw   zero, P_ATIVO(s1)
apj_prox:
    addi s1, s1, TAM_PROJ
    addi s2, s2, -1
    bnez s2, apj_loop
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# desenhar_projeteis: a0 = frame
desenhar_projeteis:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    mv   s3, a0
    la   s1, projeteis
    li   s2, MAX_PROJ
dpj_loop:
    lw   t0, P_ATIVO(s1)
    beqz t0, dpj_prox
    lw   a0, P_X(s1)
    lw   a1, P_Y(s1)
    li   a2, PROJ_LADO
    lw   a3, P_ESTILO(s1)
    mv   a4, s3
    li   a5, BRANCO
    call desenhar_caixa
dpj_prox:
    addi s1, s1, TAM_PROJ
    addi s2, s2, -1
    bnez s2, dpj_loop
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret
