# Tela: dois frames, retângulos, molduras, caixas e texto.

.data
.align 2
frame_visivel:    .word 0              # 0 ou 1

.text
# frame_escondido: a0 = endereço do frame que NÃO está aparecendo
frame_escondido:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    slli t1, t1, 20                    # 0 ou 0x00100000
    li   a0, VIDEO_FRAME0
    add  a0, a0, t1
    ret

# mostrar_frame: o frame escondido (que acabamos de desenhar) passa a aparecer
mostrar_frame:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    sw   t1, 0(t0)
    li   t0, SELETOR_FRAME
    sb   t1, 0(t0)
    ret

# preencher_frame: a0 = frame, a1 = cor   (4 pixels por sw)
preencher_frame:
    andi a1, a1, 255
    slli t0, a1, 8
    or   a1, a1, t0
    slli t0, a1, 16
    or   a1, a1, t0
    li   t1, TAMANHO_TELA
    add  t1, a0, t1
pf_loop:
    sw   a1, 0(a0)
    addi a0, a0, 4
    blt  a0, t1, pf_loop
    ret

# ---------------------------------------------------------------------------
# desenhar_retangulo: retângulo cheio, recortado nas bordas da tela
#   a0 = x   a1 = y   a2 = largura   a3 = altura   a4 = frame   a5 = cor
#   (pode ter x ou y negativo: só a parte dentro da tela é desenhada)
# ---------------------------------------------------------------------------
desenhar_retangulo:
    add  t0, a0, a2                    # t0 = x final (não incluso)
    add  t1, a1, a3                    # t1 = y final (não incluso)
    bgez a0, dr_x0
    li   a0, 0
dr_x0:
    bgez a1, dr_y0
    li   a1, 0
dr_y0:
    li   t2, LARGURA_TELA
    ble  t0, t2, dr_x1
    mv   t0, t2
dr_x1:
    li   t2, ALTURA_TELA
    ble  t1, t2, dr_y1
    mv   t1, t2
dr_y1:
    bge  a0, t0, dr_fim                # nada dentro da tela
    bge  a1, t1, dr_fim
    li   t2, LARGURA_TELA
    mul  t3, a1, t2                    # t3 = começo da linha y
    add  t3, t3, a4
dr_linha:
    add  t4, t3, a0                    # primeiro pixel da linha
    add  t5, t3, t0                    # fim da linha
dr_coluna:
    sb   a5, 0(t4)
    addi t4, t4, 1
    blt  t4, t5, dr_coluna
    addi t3, t3, LARGURA_TELA          # próxima linha = +320 bytes
    addi a1, a1, 1
    blt  a1, t1, dr_linha
dr_fim:
    ret

# desenhar_moldura: só a borda (2 px) de um retângulo. Mesmos argumentos.
desenhar_moldura:
    addi sp, sp, -28
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s5, 20(sp)
    sw   s6, 24(sp)
    mv   s1, a0
    mv   s2, a1
    mv   s3, a2
    mv   s4, a3
    mv   s5, a4
    mv   s6, a5
    li   a3, 2                         # cima
    call desenhar_retangulo
    mv   a0, s1                        # baixo
    add  a1, s2, s4
    addi a1, a1, -2
    mv   a2, s3
    li   a3, 2
    mv   a4, s5
    mv   a5, s6
    call desenhar_retangulo
    mv   a0, s1                        # esquerda
    mv   a1, s2
    li   a2, 2
    mv   a3, s4
    mv   a4, s5
    mv   a5, s6
    call desenhar_retangulo
    add  a0, s1, s3                    # direita
    addi a0, a0, -2
    mv   a1, s2
    li   a2, 2
    mv   a3, s4
    mv   a4, s5
    mv   a5, s6
    call desenhar_retangulo
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s5, 20(sp)
    lw   s6, 24(sp)
    addi sp, sp, 28
    ret

# desenhar_caixa: quadrado cheio (a3 = 0) ou vazado (a3 = 1)
#   a0 = x   a1 = y   a2 = lado   a3 = estilo   a4 = frame   a5 = cor
desenhar_caixa:
    bnez a3, dcx_vazado
    mv   a3, a2
    j    desenhar_retangulo            # (tail: ela volta direto para quem nos chamou)
dcx_vazado:
    mv   a3, a2
    j    desenhar_moldura


# ===========================================================================
#  TEXTO (fonte 3 x 5; cada pixel vira um quadrado de "escala" px)
# ===========================================================================

# desenhar_texto: a0 = texto (termina com 0)  a1 = x  a2 = y  a3 = escala
#                 a4 = frame  a5 = cor
desenhar_texto:
    addi sp, sp, -28
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s5, 20(sp)
    sw   s6, 24(sp)
    mv   s1, a0
    mv   s2, a1
    mv   s3, a2
    mv   s4, a3
    mv   s5, a4
    mv   s6, a5
dt_loop:
    lbu  t0, 0(s1)
    beqz t0, dt_fim
    addi t0, t0, -47                   # índice na fonte = caractere - '/'
    bltz t0, dt_prox                   # fora da fonte: espaço
    li   t1, 23
    bge  t0, t1, dt_prox
    slli t0, t0, 1                     # x 2 (cada desenho é uma half)
    la   t1, fonte
    add  t1, t1, t0
    lhu  a0, 0(t1)
    mv   a1, s2
    mv   a2, s3
    mv   a3, s4
    mv   a4, s5
    mv   a5, s6
    call desenhar_glifo
dt_prox:
    slli t0, s4, 2                     # avança 4 pixels da fonte (3 + 1 de espaço)
    add  s2, s2, t0
    addi s1, s1, 1
    j    dt_loop
dt_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s5, 20(sp)
    lw   s6, 24(sp)
    addi sp, sp, 28
    ret

# desenhar_glifo: a0 = 15 bits do desenho   a1 = x   a2 = y   a3 = escala
#                 a4 = frame   a5 = cor
#   Mesma ideia do desenhar_imagem_escala do jogo: cada pixel aceso vira um
#   quadrado escala x escala.
desenhar_glifo:
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s5, 20(sp)
    sw   s6, 24(sp)
    sw   s7, 28(sp)
    mv   s1, a0
    mv   s2, a1
    mv   s3, a2
    mv   s4, a3
    mv   s5, a4
    mv   s6, a5
    li   s7, 14                        # bit atual: 14 = canto de cima à esquerda
dg_loop:
    srl  t0, s1, s7
    andi t0, t0, 1
    beqz t0, dg_prox
    li   t1, 14
    sub  t1, t1, s7                    # t1 = número do pixel (0 a 14)
    li   t2, 3
    divu t3, t1, t2                    # linha = pixel / 3
    remu t4, t1, t2                    # coluna = pixel % 3
    mul  t4, t4, s4
    add  a0, s2, t4                    # x + coluna x escala
    mul  t3, t3, s4
    add  a1, s3, t3                    # y + linha x escala
    mv   a2, s4
    mv   a3, s4
    mv   a4, s5
    mv   a5, s6
    call desenhar_retangulo
dg_prox:
    addi s7, s7, -1
    bgez s7, dg_loop
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s5, 20(sp)
    lw   s6, 24(sp)
    lw   s7, 28(sp)
    addi sp, sp, 32
    ret
