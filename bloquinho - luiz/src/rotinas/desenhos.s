############################################################################
#  MONTAR OS DESENHOS (roda UMA vez, no começo do jogo)  (código do jogo original)
#
#  Os gráficos são desenhados em texto dentro do próprio assembly
#  (dados/graficos.s e dados/fonte.s): uma letra por pixel. Esta rotina
#  transforma esse texto no formato que as rotinas de desenho usam:
#
#  1) IMAGENS (tabela_desenhos: imagem, paleta, imagem, paleta, ..., 0)
#     A paleta é uma lista de pares  letra, cor  terminada em 0:
#          pal_xxx: .byte '.',0xC7, 'R',0x07, 0
#     Com ela monto uma tabela de tradução de 256 bytes (traducao[letra] = cor)
#     e troco, NO PRÓPRIO LUGAR, cada letra da imagem pela sua cor.
#
#  2) MAPAS (tabela_mapas: mapa, mapa, ..., 0)
#     Cada letra vira o número do bloco:  '.' = 0,  '1'..'9' = 1..9,
#     'A'..'Z' = 10..35  (minúsculas valem o mesmo que maiúsculas).
#
#  3) FONTE (desenho_fonte: código, 12 linhas de 5 letras, ..., -1)
#     Cada linha de 5 letras ('#' = aceso) vira 1 byte: bit 4 = coluna da
#     esquerda ... bit 0 = coluna da direita. Vai para 'fonte'.
#
#  ATENÇÃO: como a troca é no próprio lugar, só pode rodar UMA vez.
############################################################################

.data                                  # área de dados
traducao:       .space 256             # tabela letra -> cor (refeita para cada imagem)

.text                                  # área de código

montar_desenhos:
    # ---------------- 1) imagens ----------------
    la   a0, tabela_desenhos           # a0 aponta para a lista de (imagem, paleta)
md_imagem:
    lw   a1, 0(a0)                     # a1 = endereço da imagem
    beqz a1, md_mapas                  # se é 0, acabaram as imagens: vou para os mapas
    lw   a2, 4(a0)                     # a2 = endereço da paleta dessa imagem

    # começo com tudo transparente: letra fora da paleta não aparece
    la   t0, traducao                  # t0 = começo da tabela de tradução
    li   t1, COR_TRANSPARENTE          # t1 = 0xC7 (cor transparente)
    li   t2, 256                       # t2 = 256 posições para preencher
md_limpa:
    sb   t1, 0(t0)                     # coloco transparente nessa posição
    addi t0, t0, 1                     # próxima posição
    addi t2, t2, -1                    # falta uma a menos
    bnez t2, md_limpa                  # se ainda falta, repito
md_paleta:
    lbu  t1, 0(a2)                     # t1 = letra do par
    beqz t1, md_traduz                 # se é 0, a paleta acabou: vou traduzir a imagem
    lbu  t2, 1(a2)                     # t2 = cor do par
    la   t0, traducao                  # t0 = começo da tabela de tradução
    add  t0, t0, t1                    # t0 = posição da letra na tabela
    sb   t2, 0(t0)                     # traducao[letra] = cor
    addi a2, a2, 2                     # ando 2 bytes: próximo par da paleta
    j    md_paleta                     # repito

md_traduz:
    lw   t1, 0(a1)                     # t1 = largura da imagem
    lw   t2, 4(a1)                     # t2 = altura da imagem
    mul  t2, t1, t2                    # t2 = número de pixels (largura * altura)
    addi t1, a1, 8                     # t1 = primeiro pixel (depois das 2 words)
    la   t3, traducao                  # t3 = começo da tabela de tradução
md_pixel:
    beqz t2, md_prox_imagem            # se não falta pixel, terminei esta imagem
    lbu  t4, 0(t1)                     # t4 = a letra desse pixel...
    add  t4, t4, t3                    # ...vira a posição dela na tabela...
    lbu  t4, 0(t4)                     # ...e pego a cor
    sb   t4, 0(t1)                     # escrevo a cor por cima da letra (no próprio lugar)
    addi t1, t1, 1                     # próximo pixel
    addi t2, t2, -1                    # falta um a menos
    j    md_pixel                      # repito
md_prox_imagem:
    addi a0, a0, 8                     # ando 8 bytes: próximo par (imagem, paleta)
    j    md_imagem                     # repito

    # ---------------- 2) mapas ----------------
md_mapas:
    la   a0, tabela_mapas              # a0 aponta para a lista de mapas
md_mapa:
    lw   a1, 0(a0)                     # a1 = endereço do mapa
    beqz a1, md_fonte                  # se é 0, acabaram os mapas: vou para a fonte
    lw   t1, 0(a1)                     # t1 = colunas do mapa
    lw   t2, 4(a1)                     # t2 = linhas do mapa
    mul  t2, t1, t2                    # t2 = número de blocos
    addi t1, a1, 8                     # t1 = primeiro bloco (depois das 2 words)
md_bloco:
    beqz t2, md_prox_mapa              # se não falta bloco, terminei este mapa
    lbu  t4, 0(t1)                     # t4 = letra desse bloco
    li   t5, 'a'                       # t5 = 'a'
    blt  t4, t5, md_bl_maiuscula       # se é menor que 'a', não é minúscula: pulo
    addi t4, t4, -32                   # minúscula vira maiúscula (tiro 32)
md_bl_maiuscula:
    li   t5, 'A'                       # t5 = 'A'
    bge  t4, t5, md_bl_letra           # se é letra (A..Z), vou tratar
    li   t5, '1'                       # t5 = '1'
    blt  t4, t5, md_bl_vazio           # menor que '1' ('.', '0'...): bloco vazio
    li   t5, '9'                       # t5 = '9'
    bgt  t4, t5, md_bl_vazio           # maior que '9' (e não letra): bloco vazio
    addi t4, t4, -48                   # '1'..'9' vira 1..9 (tiro o código do '0')
    j    md_bl_grava                   # vou gravar
md_bl_letra:
    addi t4, t4, -55                   # 'A'..'Z' vira 10..35
    j    md_bl_grava                   # vou gravar
md_bl_vazio:
    li   t4, 0                         # bloco vazio = 0
md_bl_grava:
    sb   t4, 0(t1)                     # escrevo o número do bloco no lugar da letra
    addi t1, t1, 1                     # próximo bloco
    addi t2, t2, -1                    # falta um a menos
    j    md_bloco                      # repito
md_prox_mapa:
    addi a0, a0, 4                     # próximo mapa da lista
    j    md_mapa                       # repito

    # ---------------- 3) fonte ----------------
md_fonte:
    la   a0, desenho_fonte             # a0 aponta para a fonte desenhada em texto
md_letra:
    lw   t0, 0(a0)                     # t0 = código da letra
    bltz t0, md_fim                    # se é -1, a fonte acabou
    addi a0, a0, 4                     # pulo a word do código
    li   t1, ALT_LETRA                 # t1 = 12 bytes por letra
    mul  t0, t0, t1                    # t0 = código * 12
    la   t1, fonte                     # t1 = começo da tabela 'fonte'
    add  t1, t1, t0                    # t1 = onde vão os 12 bytes desta letra
    li   t2, ALT_LETRA                 # t2 = linhas que faltam (12)
md_linha:
    li   t3, 0                         # t3 = byte da linha (começa zerado)
    li   t4, 5                         # t4 = colunas que faltam (5)
md_coluna:
    slli t3, t3, 1                     # empurro os bits para abrir espaço para a próxima coluna
    lbu  t5, 0(a0)                     # t5 = caractere desta coluna
    li   t6, '#'                       # t6 = '#'
    bne  t5, t6, md_apagado            # se não é '#', o pixel fica apagado
    ori  t3, t3, 1                     # é '#': acendo o bit
md_apagado:
    addi a0, a0, 1                     # próximo caractere
    addi t4, t4, -1                    # falta uma coluna a menos
    bnez t4, md_coluna                 # se ainda falta, repito
    sb   t3, 0(t1)                     # guardo o byte da linha na 'fonte'
    addi t1, t1, 1                     # próximo byte da letra
    addi t2, t2, -1                    # falta uma linha a menos
    bnez t2, md_linha                  # se ainda falta, repito
    j    md_letra                      # próxima letra (12 x 5 = 60 bytes: já fica alinhado)
md_fim:
    ret                                # terminei tudo: volto
