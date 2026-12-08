# Vídeo: dois frames (um aparece enquanto o outro é desenhado) e retângulos.

.data
.align 2
frame_visivel:  .word 0              # 0 ou 1

.text
# frame_escondido: a0 = endereço do frame que NÃO está aparecendo
frame_escondido:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    slli t1, t1, 20
    li   a0, VIDEO_FRAME0
    add  a0, a0, t1
    ret

# mostrar_frame: troca os frames (o que acabou de ser desenhado aparece)
mostrar_frame:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    sw   t1, 0(t0)
    li   t0, SELETOR_FRAME
    sb   t1, 0(t0)
    ret

# preencher_frame: a0 = frame, a1 = cor.  Pinta a tela inteira (4 pixels por sw)
preencher_frame:
    andi a1, a1, 255
    slli t0, a1, 8
    or   a1, a1, t0
    slli t0, a1, 16
    or   a1, a1, t0
    li   t1, TAMANHO_TELA
    add  t1, a0, t1
pf_loop: # um word (4 pixels) por vez
    sw   a1, 0(a0)
    addi a0, a0, 4
    blt  a0, t1, pf_loop
    ret

# preencher_retangulo: a0 = x, a1 = y, a2 = largura, a3 = altura, a4 = cor, a5 = frame
#   Recorta o que sai da tela (x e y podem ser negativos ou passar de 320 x 240).
preencher_retangulo:
    add  t0, a0, a2                  # t0 = x final (sem incluir)
    add  t1, a1, a3                  # t1 = y final
    bgez a0, pr_x0
    li   a0, 0
pr_x0: # y negativo vira 0
    bgez a1, pr_y0
    li   a1, 0
pr_y0: # x final no máximo 320
    li   t2, LARGURA_TELA
    ble  t0, t2, pr_x1
    mv   t0, t2
pr_x1: # y final no máximo 240
    li   t2, ALTURA_TELA
    ble  t1, t2, pr_y1
    mv   t1, t2
pr_y1: # nada aparece?
    bge  a0, t0, pr_fim
    bge  a1, t1, pr_fim
pr_linha: # endereço do primeiro pixel da linha
    li   t2, LARGURA_TELA
    mul  t3, a1, t2
    add  t3, t3, a0
    add  t3, t3, a5
    sub  t4, t0, a0                  # t4 = pixels da linha
pr_px: # pinta um pixel
    sb   a4, 0(t3)
    addi t3, t3, 1
    addi t4, t4, -1
    bnez t4, pr_px
    addi a1, a1, 1
    blt  a1, t1, pr_linha
pr_fim: # fim
    ret
