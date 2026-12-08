# Colisão com o mapa, bordas da hitbox e sobreposição de caixas.

.text
# Cada passo de 1 px verifica a borda à frente antes de alterar a posição.
# Assim, mesmo com deslocamento de vários pixels, nenhum pixel é pulado.
mover_x_um_pixel: # tenta andar 1 pixel para a esquerda ou direita
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)

    mv   s1, a0
    la   t0, jogador_x
    lw   t1, 0(t0)
    add  s2, t1, s1                    # s2 = novo x

    li   t2, HIT_X1                    # indo p/ direita: borda da frente = lado direito
    blt  zero, s1, mx_borda
    li   t2, HIT_X0                    # indo p/ esquerda: lado esquerdo
mx_borda: # verifica se a lateral da frente pode avançar 1 pixel
    add  a0, s2, t2
    la   t0, jogador_y
    lw   a1, 0(t0)
    call coluna_bate
    bnez a0, mx_fim                    # bateu: não anda (a0 = 1)
    la   t0, jogador_x
    sw   s2, 0(t0)
    li   a0, 0

mx_fim: # retorna 1 se bateu na lateral ou 0 se conseguiu andar
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# --------------------------------------------------------------------------
# mover_y_um_pixel: tenta mover o estudante 1 pixel na vertical
#   a0 = direção (+1 desce, -1 sobe)
#   devolve a0 = 1 se bateu (e já zera a velocidade), 0 se andou
# --------------------------------------------------------------------------
mover_y_um_pixel: # tenta mover 1 pixel para cima ou para baixo
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)

    mv   s1, a0
    la   t0, jogador_y
    lw   t1, 0(t0)
    add  s2, t1, s1                    # s2 = novo y

    li   t2, HIT_Y1                    # descendo: borda da frente = pés
    blt  zero, s1, my_borda
    li   t2, HIT_Y0                    # subindo: cabeça
my_borda: # testa a cabeça ao subir ou os pés ao descer
    add  a1, s2, t2
    la   t0, jogador_x
    lw   a0, 0(t0)
    call linha_bate
    bnez a0, my_bateu
    la   t0, jogador_y
    sw   s2, 0(t0)
    li   a0, 0
    j    my_fim

my_bateu: # para o movimento vertical ao bater no chão ou no teto
    la   t0, jogador_vy
    sw   zero, 0(t0)
    la   t0, jogador_frac_y
    sw   zero, 0(t0)
    li   a0, 1

my_fim: # retorna 1 se bateu na vertical ou 0 se conseguiu mover
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret

# a0=x, a1=y. O pixel vira célula de 16 px com srli 4.
# linha * largura + coluna aponta para o bloco depois do cabeçalho.
ponto_solido: # recebe um pixel e diz se ele bloqueia a passagem
    bltz a0, ps_sim
    bltz a1, ps_sim                    # teto: não deixa sair pelo topo da tela
    li   t0, ALTURA_TELA
    bge  a1, t0, ps_sim

    la   t0, arena_ativa
    lw   t0, 0(t0)
    beqz t0, ps_mapa
    li   t0, ARENA_X
    blt  a0, t0, ps_sim                # parede invisível da arena

ps_mapa: # acha a célula do pixel e verifica se o bloco é sólido
    la   t0, mapa_atual
    lw   t3, 0(t0)                     # t3 = largura do mapa (em blocos)
    srli t1, a0, 4                     # t1 = coluna no mapa  (x / 16)
    bge  t1, t3, ps_sim                # depois do fim do mapa: parede
    srli t2, a1, 4                     # t2 = linha           (y / 16)
    mul  t2, t2, t3
    add  t2, t2, t1                    # t2 = índice do bloco
    add  t2, t2, t0
    lbu  t2, 8(t2)                     # número do bloco (pula os 2 words do cabeçalho)
    la   t0, bloco_solido
    add  t0, t0, t2
    lbu  a0, 0(t0)                     # 1 = sólido, 0 = vazio/enfeite
    ret
ps_sim: # retorna 1 para indicar que a passagem está bloqueada
    li   a0, 1
    ret

# a0=x, a1=y. Usa as mesmas células de 16 px; fora do mapa não é perigo.
ponto_perigo: # verifica se o pixel está em espinho ou curto-circuito
    bltz a0, pp_nao
    bltz a1, pp_nao
    srli t1, a0, 4
    srli t2, a1, 4
    la   t0, mapa_atual
    lw   t3, 0(t0)
    bge  t1, t3, pp_nao
    lw   t4, 4(t0)
    bge  t2, t4, pp_nao
    mul  t2, t2, t3
    add  t2, t2, t1
    add  t0, t0, t2
    lbu  t0, 8(t0)
    slti a0, t0, 2                    # espinho (2) ou circuito (3)
    xori a0, a0, 1
    ret
pp_nao: # retorna 0 para indicar que o ponto não causa dano
    li   a0, 0
    ret

# Coluna: três amostras (topo, meio, pés). Linha: duas (esquerda, direita).
coluna_bate: # testa topo, meio e base da lateral da hitbox
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)

    mv   s1, a0
    mv   s2, a1

    mv   a0, s1
    addi a1, s2, HIT_Y0
    call ponto_solido
    bnez a0, cb_fim

    mv   a0, s1
    addi a1, s2, HIT_MEIO
    call ponto_solido
    bnez a0, cb_fim

    mv   a0, s1
    addi a1, s2, HIT_Y1
    call ponto_solido

cb_fim: # retorna se algum ponto da lateral encontrou um sólido
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# --------------------------------------------------------------------------
# linha_bate: uma linha horizontal da hitbox toca algum bloco?
#   a0 = x do estudante     a1 = y da linha
#   devolve a0 = 1 se o canto esquerdo ou o direito da hitbox está num bloco
# --------------------------------------------------------------------------
linha_bate: # testa os cantos da cabeça ou dos pés contra o mapa
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)

    mv   s1, a0
    mv   s2, a1

    addi a0, s1, HIT_X0
    mv   a1, s2
    call ponto_solido
    bnez a0, lb_fim

    addi a0, s1, HIT_X1
    mv   a1, s2
    call ponto_solido

lb_fim: # retorna se um dos cantos encontrou um bloco sólido
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# --------------------------------------------------------------------------
# encosta_no_jogador: a caixa (x0, y0) - (x1, y1) encosta na hitbox do estudante?
#   a0 = x0   a1 = y0   a2 = x1   a3 = y1   (inclusivos, coordenadas do mundo)
#   devolve a0 = 1 se encosta
# --------------------------------------------------------------------------
encosta_no_jogador: # compara as bordas da caixa e da hitbox para achar contato
    la   t0, jogador_x
    lw   t0, 0(t0)
    la   t1, jogador_y
    lw   t1, 0(t1)
    addi t2, t0, HIT_X1                # direita do estudante
    blt  t2, a0, ej_nao
    addi t2, t0, HIT_X0                # esquerda
    blt  a2, t2, ej_nao
    addi t2, t1, HIT_Y1                # pés
    blt  t2, a1, ej_nao
    addi t2, t1, HIT_Y0                # topo
    blt  a3, t2, ej_nao
    li   a0, 1
    ret
ej_nao: # retorna 0 porque existe distância entre as duas caixas
    li   a0, 0
    ret

# A caixa laranja permite testar as quatro comparações e o empurrão.
verificar_contato: # fecha a arena ao entrar e verifica contato com a caixa
    la   t0, estado_jogo
    lw   t0, 0(t0)
    bnez t0, vc_fim
    la   t0, jogador_x
    lw   t0, 0(t0)
    addi t0, t0, HIT_X0
    li   t1, ARENA_X
    blt  t0, t1, vc_caixa
    la   t0, arena_ativa
    li   t1, 1
    sw   t1, 0(t0)
vc_caixa: # testa se a caixa laranja tocou e escolhe o empurrão
    addi sp, sp, -16
    sw   ra, 0(sp)
    li   a0, CAIXA_X0
    li   a1, CAIXA_Y0
    li   a2, CAIXA_X1
    li   a3, CAIXA_Y1
    call encosta_no_jogador
    lw   ra, 0(sp)
    addi sp, sp, 16
    beqz a0, vc_fim
    la   t0, jogador_x
    lw   t0, 0(t0)
    addi t0, t0, 8
    li   t1, 294
    li   a0, -1
    blt  t0, t1, vc_dano
    li   a0, 1
vc_dano: # chama a rotina de dano com a direção do empurrão
    tail dano_jogador
vc_fim: # termina quando o teste não precisa aplicar dano
    ret
