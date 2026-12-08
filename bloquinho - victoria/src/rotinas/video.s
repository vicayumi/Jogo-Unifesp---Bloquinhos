# Desenho dos blocos, estudante, partículas, vidas e painel de teste.

.data
.align 2
frame_visivel:     .word 0

.text
# O registrador s7 aponta para o frame oculto durante o desenho.
desenhar: # monta a imagem fora da tela e mostra o quadro pronto
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s7, 20(sp)
    la   t0, frame_visivel
    lw   s4, 0(t0)
    xori s4, s4, 1
    slli s7, s4, 20
    li   t0, VIDEO_FRAME0
    add  s7, s7, t0
    mv   t0, s7
    li   t1, 76800
    add  t1, t1, t0
    li   t2, 0x49494949
dv_limpar: # preenche o quadro oculto com a cor de fundo
    sw   t2, 0(t0)
    addi t0, t0, 4
    bltu t0, t1, dv_limpar

    li   a0, ARENA_X
    li   a1, 56
    li   a2, 1
    li   a3, 136
    li   a4, 0x91
    la   t0, arena_ativa
    lw   t0, 0(t0)
    beqz t0, dv_marca
    li   a2, 2
    li   a4, 0xcf
dv_marca: # desenha a linha da arena e prepara o desenho do mapa
    call retangulo

    la   s1, mapa_atual
    addi s1, s1, 8
    li   s2, 0
    li   s3, 0
dv_bloco: # pinta a célula do mapa se ela tiver um bloco
    lbu  t0, 0(s1)
    beqz t0, dv_prox
    la   t1, cor_bloco
    add  t1, t1, t0
    lbu  a4, 0(t1)
    mv   a0, s2
    mv   a1, s3
    li   a2, 16
    li   a3, 16
    call retangulo
dv_prox: # avança no mapa e desenha a caixa após a última célula
    addi s1, s1, 1
    addi s2, s2, 16
    li   t0, LARGURA_TELA
    blt  s2, t0, dv_bloco
    li   s2, 0
    addi s3, s3, 16
    li   t0, ALTURA_TELA
    blt  s3, t0, dv_bloco

    li   a0, CAIXA_X0
    li   a1, CAIXA_Y0
    li   a2, 12
    li   a3, 14
    li   a4, 0x27
    call retangulo

    la   s1, particulas
    la   s2, fim_particulas
dv_particula: # pinta um quadrado para a partícula que ainda tem vida
    lw   t0, 16(s1)
    beqz t0, dv_prox_particula
    lw   a0, 0(s1)
    lw   a1, 4(s1)
    srai a0, a0, 4
    srai a1, a1, 4
    li   a2, 2
    li   a3, 2
    li   a4, 0xff
    call retangulo
dv_prox_particula: # avança nas partículas e usa a proteção para fazer piscar
    addi s1, s1, 20
    bltu s1, s2, dv_particula

    la   t0, jogador_invuln
    lw   t0, 0(t0)
    andi t0, t0, 4
    bnez t0, dv_vidas
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, HIT_X0
    la   t0, jogador_y
    lw   a1, 0(t0)
    li   a2, 12
    li   a3, 28
    li   a4, 0xf8
    la   t0, estado_jogo
    lw   t0, 0(t0)
    beqz t0, dv_jogador
    li   a4, 0x17
dv_jogador: # pinta o retângulo que representa o estudante
    call retangulo

dv_vidas: # prepara as três posições dos marcadores de vida
    li   s1, 0
    la   t0, jogador_vidas
    lw   s2, 0(t0)
dv_vida: # define se o marcador aparece preenchido ou vazio
    slli a0, s1, 4
    addi a0, a0, 8
    li   a1, 8
    li   a2, 12
    li   a3, 8
    li   a4, 0x52
    bge  s1, s2, dv_pintar_vida
    li   a4, 0x17
dv_pintar_vida: # pinta o marcador e segue para a próxima vida
    call retangulo
    addi s1, s1, 1
    li   t0, 3
    blt  s1, t0, dv_vida

    la   s1, hud
dv_hud: # mostra uma letra e seu valor se o indicador estiver ativo
    lw   t0, 0(s1)
    beqz t0, dv_mostrar
    lw   t0, 0(t0)
    beqz t0, dv_hud_prox
    lw   a0, 8(s1)
    lw   a1, 12(s1)
    lw   a2, 16(s1)
    call glifo
    lw   t0, 4(s1)
    beqz t0, dv_hud_prox
    lw   a0, 8(s1)
    addi a0, a0, 5
    lw   a1, 12(s1)
    lw   a2, 0(t0)
    lw   t1, 20(s1)
    add  a2, a2, t1
    lw   t1, 24(s1)
    srl  a2, a2, t1
    call numero
dv_hud_prox: # segue para o próximo indicador do painel
    addi s1, s1, 28
    j    dv_hud
dv_mostrar: # troca o quadro visível pelo que acabou de ser desenhado
    la   t0, frame_visivel
    sw   s4, 0(t0)
    li   t0, SELETOR_FRAME
    sb   s4, 0(t0)
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s7, 20(sp)
    addi sp, sp, 32
    ret

# a0=x, a1=y, a2=largura, a3=altura, a4=cor. Recorta nas bordas.
retangulo: # preenche um retângulo sem desenhar fora da tela
    li   t5, LARGURA_TELA
    li   t6, ALTURA_TELA
    add  a2, a2, a0
    add  a3, a3, a1
    bge  a0, zero, rt_esq_ok
    li   a0, 0
rt_esq_ok: # ajusta o topo se o retângulo começar acima da tela
    bge  a1, zero, rt_topo_ok
    li   a1, 0
rt_topo_ok: # mantém a borda direita dentro da tela
    bge  t5, a2, rt_dir_ok
    mv   a2, t5
rt_dir_ok: # mantém a borda de baixo dentro da tela
    bge  t6, a3, rt_base_ok
    mv   a3, t6
rt_base_ok: # começa o desenho se ainda restar área após o recorte
    bge  a0, a2, rt_fim
    bge  a1, a3, rt_fim
    mul  t0, a1, t5
    add  t0, t0, s7
rt_linha: # acha o primeiro pixel e o limite da linha em memória
    add  t1, t0, a0
    add  t2, t0, a2
rt_coluna: # escreve a cor de cada pixel da linha
    sb   a4, 0(t1)
    addi t1, t1, 1
    bltu t1, t2, rt_coluna
    add  t0, t0, t5
    addi a1, a1, 1
    blt  a1, a3, rt_linha
rt_fim: # volta para a rotina que pediu o retângulo
    ret

# a0=x, a1=y, a2=valor. Escreve três dígitos decimais no painel.
numero: # mostra o valor como três dígitos no painel
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   a0, 4(sp)
    sw   a1, 8(sp)
    li   t0, 999
    bleu a2, t0, num_guardar
    mv   a2, t0
num_guardar: # divide o valor em centenas, dezenas e unidades
    sw   a2, 12(sp)
    li   t0, 100
    divu a2, a2, t0
    call glifo
    lw   a0, 4(sp)
    addi a0, a0, 4
    lw   a1, 8(sp)
    lw   a2, 12(sp)
    li   t0, 10
    divu a2, a2, t0
    remu a2, a2, t0
    call glifo
    lw   a0, 4(sp)
    addi a0, a0, 8
    lw   a1, 8(sp)
    lw   a2, 12(sp)
    li   t0, 10
    remu a2, a2, t0
    lw   ra, 0(sp)
    addi sp, sp, 16
    # O último dígito segue direto para glifo.

# a0=x, a1=y, a2=índice do caractere 3x5.
glifo: # desenha uma letra ou número de 3 por 5 pixels
    la   t0, fonte
    slli a2, a2, 1
    add  t0, t0, a2
    lhu  t0, 0(t0)
    li   t1, LARGURA_TELA
    mul  a1, a1, t1
    add  a0, a0, a1
    add  a0, a0, s7
    li   t2, 5
    li   t3, 0xff
gl_linha: # reinicia a coluna no começo de cada linha do caractere
    li   t4, 0
gl_coluna: # pinta o pixel se o bit correspondente valer 1
    andi t5, t0, 1
    beqz t5, gl_prox
    add  t5, a0, t4
    sb   t3, 0(t5)
gl_prox: # desloca o mapa de bits para ler o próximo pixel
    srli t0, t0, 1
    addi t4, t4, 1
    li   t6, 3
    blt  t4, t6, gl_coluna
    add  a0, a0, t1
    addi t2, t2, -1
    bnez t2, gl_linha
    ret

.data
.align 2
# variável que habilita, variável mostrada, x, y, glifo, soma, deslocamento
hud:
    .word debug_invencivel,0, 65,10,10,0,0
    .word debug_pulo_infinito,0, 77,10,11,0,0
    .word debug_info,jogador_x,       8,218,12,0,0
    .word debug_info,jogador_y,      46,218,13,0,0
    .word debug_info,jogador_x,      84,218,14,8,4
    .word debug_info,jogador_y,     122,218,15,27,4
    .word debug_info,jogador_frac_x,160,218,16,0,0
    .word debug_info,jogador_frac_y,198,218,17,0,0
    .word debug_info,pulo_buffer,  236,218,18,0,0
    .word debug_info,chao_timer,    274,218,19,0,0
    .word 0
fonte:                                  # 0–9, I J X Y C L H F B T
    .half 0x7b6f, 0x749a, 0x73e7, 0x79e7, 0x49ed, 0x79cf, 0x7bcf, 0x24a7, 0x7bef, 0x79ef, 0x7497, 0x7b26, 0x5aad, 0x24ad, 0x724f, 0x7249, 0x5bed, 0x12cf, 0x3aeb, 0x2497
