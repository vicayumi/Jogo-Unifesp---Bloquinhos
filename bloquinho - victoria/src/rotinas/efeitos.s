# Gerador congruente linear e partículas de dano.

.data
.align 2
semente:           .word 12345
particulas:        .space 160           # 8 registros: x, y, vx, vy, vida
fim_particulas:

.text
# LCG: guarda os 32 bits baixos e devolve os bits 16 a 30 da nova semente.
aleatorio: # usa a semente para gerar um número de 0 a 32767
    la   t0, semente
    lw   t1, 0(t0)
    li   t2, 1103515245
    mul  t1, t1, t2
    li   t2, 12345
    add  t1, t1, t2
    sw   t1, 0(t0)
    srli a0, t1, 16
    li   t2, 0x7FFF
    and  a0, a0, t2
    ret

explodir: # gera oito partículas para mostrar que o estudante levou dano
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    la   t0, jogador_x
    lw   s2, 0(t0)
    addi s2, s2, 8
    slli s2, s2, 4
    la   t0, jogador_y
    lw   s3, 0(t0)
    addi s3, s3, 13
    slli s3, s3, 4
    la   s1, particulas
ex_loop: # define a origem, a velocidade e a duração de uma partícula
    sw   s2, 0(s1)
    sw   s3, 4(s1)
    call aleatorio
    andi a0, a0, 63
    addi a0, a0, -32
    sw   a0, 8(s1)
    call aleatorio
    andi a0, a0, 31
    addi a0, a0, -48
    sw   a0, 12(s1)
    call aleatorio
    andi a0, a0, 15
    addi a0, a0, 20
    sw   a0, 16(s1)
    addi s1, s1, 20
    la   t0, fim_particulas
    bltu s1, t0, ex_loop
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret

atualizar_particulas: # move as partículas, aplica gravidade e reduz a duração
    la   t0, particulas
    la   t1, fim_particulas
ap_loop: # atualiza a posição e a vida da partícula atual
    lw   t2, 16(t0)
    beqz t2, ap_prox
    addi t2, t2, -1
    sw   t2, 16(t0)
    lw   t2, 0(t0)
    lw   t3, 8(t0)
    add  t2, t2, t3
    sw   t2, 0(t0)
    lw   t2, 4(t0)
    lw   t3, 12(t0)
    add  t2, t2, t3
    addi t3, t3, 3
    sw   t2, 4(t0)
    sw   t3, 12(t0)
ap_prox: # passa para a próxima partícula do vetor
    addi t0, t0, 20
    bltu t0, t1, ap_loop
    ret

limpar_particulas: # remove as partículas e repõe a semente inicial
    la   t0, particulas
    la   t1, fim_particulas
lp_zerar: # limpa o vetor de partículas uma palavra de cada vez
    sw   zero, 0(t0)
    addi t0, t0, 4
    bltu t0, t1, lp_zerar
    la   t0, semente
    li   t1, 12345
    sw   t1, 0(t0)
    ret
