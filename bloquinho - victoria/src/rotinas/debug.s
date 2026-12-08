# Atalhos de teste I, J, G, V, N, 9 e R.

.data
.align 2
debug_info:        .word 0
debug_invencivel:  .word 0
debug_pulo_infinito: .word 0

.text
# Teclas novas, uma ação por pressão. I/J/G alternam os bits 0 e 1.
atalhos_debug: # roda o primeiro atalho novo na ordem de teste do código
    la   t0, teclas_novas
    lw   t0, 0(t0)
    andi t1, t0, T_R
    bnez t1, reiniciar
    andi t1, t0, T_G
    beqz t1, ad_estado
    la   t2, debug_info
    j    ad_alternar
ad_estado: # testa I se a partida ainda estiver ativa
    la   t1, estado_jogo
    lw   t1, 0(t1)
    bnez t1, ad_fim
    andi t1, t0, T_I
    beqz t1, ad_j
    la   t2, debug_invencivel
    j    ad_alternar
ad_j: # confere se J foi apertado para liberar ou bloquear pulo no ar
    andi t1, t0, T_J
    beqz t1, ad_v
    la   t2, debug_pulo_infinito
ad_alternar: # inverte a opção entre ligada e desligada
    lw   t1, 0(t2)
    xori t1, t1, 1
    sw   t1, 0(t2)
    ret
ad_v: # repõe as três vidas se V foi apertado
    andi t1, t0, T_V
    beqz t1, ad_n
    la   t1, jogador_vidas
    li   t2, VIDAS_INICIAIS
    sw   t2, 0(t1)
    ret
ad_n: # cancela a proteção e força o dano final se N foi apertado
    andi t1, t0, T_N
    beqz t1, ad_9
    la   t0, debug_invencivel
    sw   zero, 0(t0)
    la   t0, jogador_invuln
    sw   zero, 0(t0)
    la   t0, jogador_vidas
    li   t1, 1
    sw   t1, 0(t0)
    li   a0, 0
    tail dano_jogador
ad_9: # leva o estudante para dentro da arena se 9 foi apertado
    andi t1, t0, T_9
    beqz t1, ad_fim
    la   t0, jogador_x
    li   t1, 263
    sw   t1, 0(t0)
    la   t0, jogador_y
    li   t1, 164
    sw   t1, 0(t0)
    la   t0, jogador_vy
    sw   zero, 0(t0)
    la   t0, jogador_frac_x
    sw   zero, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    la   t0, jogador_empurrao
    sw   zero, 0(t0)
    la   t0, pulo_buffer
    sw   zero, 0(t0)
    la   t0, chao_timer
    sw   zero, 0(t0)
ad_fim: # encerra a leitura dos atalhos neste quadro
    ret
