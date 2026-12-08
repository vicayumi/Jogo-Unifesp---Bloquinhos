############################################################################
#  ROTINAS DE VÍDEO  (código do jogo original)
#
#  Toda imagem na memória tem o formato:
#       .word largura, altura
#       .byte pixel, pixel, pixel ...   (largura * altura bytes, linha a linha)
#  O endereço de um pixel (x, y) numa tela de 320 de largura é:
#       base + y * 320 + x
############################################################################

.text                                  # área de código

# --------------------------------------------------------------------------
# desenhar_imagem
#   a0 = endereço da imagem
#   a1 = x na tela (canto superior esquerdo; pode ser negativo)
#   a2 = y na tela (idem)
#   a3 = espelhar: 0 = normal, 1 = espelhado na horizontal
#   a4 = endereço da tela de destino (frame de vídeo ou buffer 'fundo')
#
#   - pula pixels com COR_TRANSPARENTE
#   - pula pixels que cairiam fora da tela (pode desenhar metade de um sprite)
# --------------------------------------------------------------------------
desenhar_imagem:
    lw   t0, 0(a0)                     # t0 = largura da imagem (primeira word)
    lw   t1, 4(a0)                     # t1 = altura da imagem (segunda word)
    addi a0, a0, 8                     # a0 passa a apontar para o primeiro pixel
    li   t2, 0                         # t2 = linha da imagem que estou desenhando (começa na 0)

di_linha:
    bge  t2, t1, di_fim                # se já desenhei todas as linhas, terminei
    add  t3, a2, t2                    # t3 = y na tela = y + linha
    bltz t3, di_prox_linha             # se a linha está acima da tela, pulo ela
    li   t4, ALTURA_TELA               # t4 = 240
    bge  t3, t4, di_fim                # se a linha está abaixo da tela, terminei (as próximas também estão)

    li   t4, LARGURA_TELA              # t4 = 320
    mul  t5, t3, t4                    # t5 = y na tela * 320
    add  t5, t5, a4                    # t5 = endereço do começo desta linha na tela de destino
    mul  t6, t2, t0                    # t6 = linha * largura da imagem
    add  t6, t6, a0                    # t6 = endereço do começo desta linha na imagem
    li   a5, 0                         # a5 = coluna da imagem (começa na 0)

di_coluna:
    bge  a5, t0, di_prox_linha         # se já fiz todas as colunas, vou para a próxima linha
    mv   a6, a5                        # a6 = coluna de onde vou ler o pixel (normal: a mesma)
    beqz a3, di_le_pixel               # se não é espelhado, pulo o espelhamento
    sub  a6, t0, a5                    # espelhado: a6 = largura - coluna
    addi a6, a6, -1                    # a6 = largura - 1 - coluna (leio de trás para frente)
di_le_pixel:
    add  a6, a6, t6                    # a6 = endereço do pixel dentro da imagem
    lbu  a7, 0(a6)                     # a7 = cor do pixel
    li   a6, COR_TRANSPARENTE          # a6 = cor transparente (0xC7)
    beq  a7, a6, di_prox_coluna        # se o pixel é transparente, não desenho

    add  a6, a1, a5                    # a6 = x na tela = x + coluna
    bltz a6, di_prox_coluna            # se está fora da tela pela esquerda, não desenho
    bge  a6, t4, di_prox_coluna        # se está fora da tela pela direita (t4 = 320), não desenho
    add  a6, a6, t5                    # a6 = endereço do pixel na tela de destino
    sb   a7, 0(a6)                     # pinto o pixel!

di_prox_coluna:
    addi a5, a5, 1                     # próxima coluna
    j    di_coluna                     # volto para o começo do laço das colunas

di_prox_linha:
    addi t2, t2, 1                     # próxima linha
    j    di_linha                      # volto para o começo do laço das linhas

di_fim:
    ret                                # terminei de desenhar: volto


# --------------------------------------------------------------------------
# desenhar_mapa: desenha os blocos visíveis do mapa no buffer 'fundo'
#   (por cima do que já estiver lá: céu, prédios...)
#   a0 = endereço do mapa (.word colunas, linhas  + 1 byte por bloco)
#   a1 = coluna do mapa que aparece na borda esquerda da tela
#   a2 = deslocamento em pixels (0 a 15): quanto dessa coluna já saiu da tela
#
#   Rolagem suave: a câmera (em pixels) é dividida assim
#       a1 = camera_x / 16        a2 = camera_x mod 16
#   Quando a2 > 0, aparece um bloco extra (parcial) na borda direita.
# --------------------------------------------------------------------------
desenhar_mapa:
    addi sp, sp, -28                   # abro espaço de 28 bytes na pilha (7 words)
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s0, 4(sp)                     # guardo s0
    sw   s1, 8(sp)                     # guardo s1
    sw   s2, 12(sp)                    # guardo s2
    sw   s3, 16(sp)                    # guardo s3
    sw   s4, 20(sp)                    # guardo s4
    sw   s5, 24(sp)                    # guardo s5

    lw   s0, 0(a0)                     # s0 = quantas colunas o mapa inteiro tem
    addi s1, a0, 8                     # s1 = endereço do primeiro bloco (depois do cabeçalho)
    mv   s2, a1                        # s2 = coluna inicial (da câmera)
    mv   s5, a2                        # s5 = deslocamento em pixels (0 a 15)

    # desenha cada bloco (por cima do que já está no 'fundo')
    li   s3, 0                         # s3 = linha (0 a 14)
dm_linha:
    li   s4, 0                         # s4 = coluna na tela (0 a 19)
dm_coluna:
    add  t0, s2, s4                    # t0 = coluna no mapa = coluna inicial + coluna na tela
    bge  t0, s0, dm_prox               # se passou do fim do mapa, deixo vazio (só o céu)
    mul  t1, s3, s0                    # t1 = linha * colunas do mapa
    add  t1, t1, t0                    # t1 = linha * colunas + coluna (posição do bloco no mapa)
    add  t1, t1, s1                    # t1 = endereço do bloco
    lbu  t1, 0(t1)                     # t1 = número do bloco
    beqz t1, dm_prox                   # se o número é 0, não tem bloco aqui

    la   t2, blocos                    # t2 = endereço da tabela de blocos (número -> imagem)
    slli t1, t1, 2                     # t1 = número * 4 (cada entrada da tabela tem 4 bytes)
    add  t2, t2, t1                    # t2 = endereço da entrada deste bloco
    lw   a0, 0(t2)                     # a0 = endereço da imagem do bloco
    slli a1, s4, 4                     # a1 = coluna na tela * 16 (x do bloco)...
    sub  a1, a1, s5                    # ... menos o deslocamento da câmera
    slli a2, s3, 4                     # a2 = linha * 16 (y do bloco)
    call desenhar_camada               # desenho o bloco no 'fundo' (rotina rápida, logo abaixo)

dm_prox:
    addi s4, s4, 1                     # próxima coluna da tela
    li   t0, COLUNAS_TELA              # t0 = 20 colunas
    beqz s5, dm_limite                 # se não há deslocamento, o limite é 20
    addi t0, t0, 1                     # com deslocamento, desenho 1 coluna a mais (21)
dm_limite:
    blt  s4, t0, dm_coluna             # se ainda não fiz todas as colunas, repito
    addi s3, s3, 1                     # próxima linha
    li   t0, LINHAS_TELA               # t0 = 15 linhas
    blt  s3, t0, dm_linha              # se ainda não fiz todas as linhas, repito

    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s0, 4(sp)                     # devolvo s0
    lw   s1, 8(sp)                     # devolvo s1
    lw   s2, 12(sp)                    # devolvo s2
    lw   s3, 16(sp)                    # devolvo s3
    lw   s4, 20(sp)                    # devolvo s4
    lw   s5, 24(sp)                    # devolvo s5
    addi sp, sp, 28                    # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_camada: desenha uma imagem no buffer 'fundo', com recorte e transparência
#   a0 = imagem (.word largura, altura + 1 byte por pixel; 0xC7 = transparente)
#   a1 = x na tela (pode ser negativo ou maior que 320)
#   a2 = y na tela
#   Só percorre a parte que aparece na tela.
# --------------------------------------------------------------------------
desenhar_camada:
    lw   t0, 0(a0)                     # t0 = largura da imagem
    lw   t1, 4(a0)                     # t1 = altura da imagem
    addi a0, a0, 8                     # a0 = primeiro pixel da imagem

    # colunas visíveis da imagem: de t2 até t3 (sem incluir t3)
    li   t2, 0                         # t2 = primeira coluna visível (começa na 0)
    bgez a1, dcm_x0                    # se x não é negativo, pulo
    sub  t2, zero, a1                  # x negativo: começou fora da tela, t2 = -x
dcm_x0:
    li   t3, LARGURA_TELA              # t3 = 320
    sub  t3, t3, a1                    # t3 = 320 - x (quantas colunas cabem até a borda direita)
    ble  t3, t0, dcm_x1                # se t3 já é menor ou igual à largura, pulo
    mv   t3, t0                        # senão, t3 = largura (não passo do fim da imagem)
dcm_x1:
    bge  t2, t3, dcm_fim               # se não aparece nenhuma coluna, terminei

    # linhas visíveis da imagem: de t4 até t5 (sem incluir t5)
    li   t4, 0                         # t4 = primeira linha visível (começa na 0)
    bgez a2, dcm_y0                    # se y não é negativo, pulo
    sub  t4, zero, a2                  # y negativo: t4 = -y
dcm_y0:
    li   t5, ALTURA_TELA               # t5 = 240
    sub  t5, t5, a2                    # t5 = 240 - y (quantas linhas cabem até a borda de baixo)
    ble  t5, t1, dcm_y1                # se t5 já é menor ou igual à altura, pulo
    mv   t5, t1                        # senão, t5 = altura
dcm_y1:
    bge  t4, t5, dcm_fim               # se não aparece nenhuma linha, terminei

    # a3 = onde começar na imagem; a4 = onde começar no 'fundo'
    mul  a3, t4, t0                    # a3 = primeira linha visível * largura
    add  a3, a3, a0                    # a3 = endereço do começo dessa linha na imagem
    add  a3, a3, t2                    # a3 = endereço do primeiro pixel visível
    add  a4, a2, t4                    # a4 = y na tela da primeira linha visível
    li   a5, LARGURA_TELA              # a5 = 320
    mul  a4, a4, a5                    # a4 = y * 320
    add  a4, a4, a1                    # a4 = y * 320 + x
    add  a4, a4, t2                    # a4 = somo as colunas cortadas
    la   a5, fundo                     # a5 = endereço do buffer 'fundo'
    add  a4, a4, a5                    # a4 = endereço do primeiro pixel no 'fundo'

    sub  a6, t3, t2                    # a6 = quantos pixels aparecem por linha
    sub  t0, t0, a6                    # t0 = quanto pular na imagem para chegar na linha seguinte
    li   a2, LARGURA_TELA              # a2 = 320
    sub  a2, a2, a6                    # a2 = quanto pular no 'fundo' para chegar na linha seguinte
    sub  t5, t5, t4                    # t5 = quantas linhas vou desenhar
    li   t6, COR_TRANSPARENTE          # t6 = cor transparente
dcm_linha:
    srli a7, a6, 2                     # a7 = pixels por linha / 4
    slli a7, a7, 2                     # a7 = pixels da linha em grupos de 4 (arredondado para baixo)
    add  a5, a3, a7                    # a5 = onde terminam os grupos de 4
    add  a0, a3, a6                    # a0 = onde termina a linha
    bge  a3, a5, dcm_resto             # se não tem nenhum grupo de 4, vou para os pixels que sobram
dcm_grupo:                             # 4 pixels por volta (menos instruções por pixel)
    lbu  a1, 0(a3)                     # a1 = cor do 1o pixel do grupo
    beq  a1, t6, dcm_g1                # se é transparente, deixo o que já estava
    sb   a1, 0(a4)                     # senão, pinto
dcm_g1:
    lbu  a1, 1(a3)                     # a1 = cor do 2o pixel
    beq  a1, t6, dcm_g2                # transparente: pulo
    sb   a1, 1(a4)                     # pinto
dcm_g2:
    lbu  a1, 2(a3)                     # a1 = cor do 3o pixel
    beq  a1, t6, dcm_g3                # transparente: pulo
    sb   a1, 2(a4)                     # pinto
dcm_g3:
    lbu  a1, 3(a3)                     # a1 = cor do 4o pixel
    beq  a1, t6, dcm_g4                # transparente: pulo
    sb   a1, 3(a4)                     # pinto
dcm_g4:
    addi a3, a3, 4                     # avanço 4 pixels na imagem
    addi a4, a4, 4                     # avanço 4 pixels no 'fundo'
    blt  a3, a5, dcm_grupo             # se ainda tem grupos de 4, repito
dcm_resto:                             # os 0 a 3 pixels que sobraram
    bge  a3, a0, dcm_prox              # se não sobrou nenhum, vou para a próxima linha
dcm_pixel:
    lbu  a1, 0(a3)                     # a1 = cor do pixel
    beq  a1, t6, dcm_pula              # transparente: pulo
    sb   a1, 0(a4)                     # senão, pinto
dcm_pula:
    addi a3, a3, 1                     # próximo pixel na imagem
    addi a4, a4, 1                     # próximo pixel no 'fundo'
    blt  a3, a0, dcm_pixel             # se ainda não cheguei no fim da linha, repito
dcm_prox:
    add  a3, a3, t0                    # pulo para o começo da próxima linha na imagem
    add  a4, a4, a2                    # pulo para o começo da próxima linha no 'fundo'
    addi t5, t5, -1                    # falta uma linha a menos
    bnez t5, dcm_linha                 # se ainda faltam linhas, repito
dcm_fim:
    ret                                # volto


# --------------------------------------------------------------------------
# copiar_fundo: copia o buffer 'fundo' para um frame de vídeo
#   a0 = endereço do frame de destino
#   Copia 32 bytes por volta (8 lw e 8 sw), por isso é rápido.
# --------------------------------------------------------------------------
copiar_fundo:
    la   t0, fundo                     # t0 = endereço do começo do buffer 'fundo' (origem)
    li   t1, TAMANHO_TELA              # t1 = 76800
    add  t1, t1, t0                    # t1 = endereço do fim do buffer
cf_loop:                               # cada volta copia 32 bytes
    lw   t2, 0(t0)                     # leio 4 bytes da origem
    lw   t3, 4(t0)                     # leio os 4 bytes seguintes
    lw   t4, 8(t0)                     # leio mais 4
    lw   t5, 12(t0)                    # leio mais 4
    lw   t6, 16(t0)                    # leio mais 4
    lw   a1, 20(t0)                    # leio mais 4
    lw   a2, 24(t0)                    # leio mais 4
    lw   a3, 28(t0)                    # leio mais 4 (já são 32 bytes lidos)
    sw   t2, 0(a0)                     # escrevo os 4 primeiros bytes no destino
    sw   t3, 4(a0)                     # escrevo os 4 seguintes
    sw   t4, 8(a0)                     # escrevo mais 4
    sw   t5, 12(a0)                    # escrevo mais 4
    sw   t6, 16(a0)                    # escrevo mais 4
    sw   a1, 20(a0)                    # escrevo mais 4
    sw   a2, 24(a0)                    # escrevo mais 4
    sw   a3, 28(a0)                    # escrevo mais 4 (32 bytes copiados)
    addi t0, t0, 32                    # avanço 32 bytes na origem
    addi a0, a0, 32                    # avanço 32 bytes no destino
    blt  t0, t1, cf_loop               # se ainda não cheguei no fim, repito
    ret                                # terminei a cópia: volto
