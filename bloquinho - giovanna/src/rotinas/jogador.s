# O bloquinho: andar com A e D e desenho na tela.

.data
.align 2
jogador_x:      .word 40             # posição NO MUNDO, em pixels
jogador_y:      .word 184            # em pé no chão (linha 13 começa em y = 208)

.text
# mover_jogador: A e D andam; o jogador não sai do mapa
mover_jogador:
    addi sp, sp, -4
    sw   ra, 0(sp)
    li   a0, SC_D
    call tecla_pressionada
    beqz a0, mj_esq
    la   t0, jogador_x
    lw   t1, 0(t0)
    addi t1, t1, VEL_JOGADOR
    sw   t1, 0(t0)
mj_esq: # tecla A
    li   a0, SC_A
    call tecla_pressionada
    beqz a0, mj_limites
    la   t0, jogador_x
    lw   t1, 0(t0)
    li   t2, VEL_JOGADOR
    sub  t1, t1, t2
    sw   t1, 0(t0)
mj_limites: # mínimo = 0
    la   t0, jogador_x
    lw   t1, 0(t0)
    bgez t1, mj_dir
    li   t1, 0
mj_dir: # máximo = colunas * 16 - largura do jogador
    la   t2, mapa_atual
    lw   t2, 0(t2)
    lw   t2, 0(t2)
    slli t2, t2, 4
    li   t3, JOGADOR_LARG
    sub  t2, t2, t3
    ble  t1, t2, mj_guarda
    mv   t1, t2
mj_guarda: # salva a posição
    sw   t1, 0(t0)
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

# desenhar_jogador: a0 = frame.  O bloquinho na tela fica em jogador_x - camera_x
desenhar_jogador:
    mv   a5, a0
    la   t0, jogador_x
    lw   a0, 0(t0)
    la   t0, camera_x
    lw   t0, 0(t0)
    sub  a0, a0, t0
    la   t0, jogador_y
    lw   a1, 0(t0)
    li   a2, JOGADOR_LARG
    li   a3, JOGADOR_ALT
    li   a4, COR_JOGADOR
    tail preencher_retangulo
