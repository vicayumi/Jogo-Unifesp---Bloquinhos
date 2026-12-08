############################################################################
#  TEXTO NA TELA (sem ecall)  (código do jogo original)
#
#  O texto é escrito com .string no próprio assembly, com acentos normais:
#       msg_ola: .string "Olá, calouro!\nBoa sorte."
#  O assembler guarda os acentos em UTF-8 (2 ou 3 bytes por letra);
#  proximo_caractere converte isso para a posição da letra na tabela 'fonte'
#  (dados/fonte.s, onde cada letra está desenhada em texto).
#
#  Cada letra ocupa 6 x 12 pixels (vezes a escala). '\n' pula de linha.
############################################################################

.eqv LARG_LETRA   6                    # largura de uma letra: 5 pixels da letra + 1 de espaço
.eqv ALT_LETRA    12                   # altura de uma letra: 12 pixels
.eqv CENTRO       -1                   # uso como x para centralizar cada linha do texto

.text                                  # área de código

# --------------------------------------------------------------------------
# proximo_caractere: lê uma letra (UTF-8) do texto
#   a0 = endereço   ->   a0 = código da letra na fonte (0 = fim do texto)
#                         a1 = endereço da letra seguinte
# --------------------------------------------------------------------------
proximo_caractere:
    lbu  t0, 0(a0)                     # t0 = primeiro byte da letra
    addi a1, a0, 1                     # a1 = endereço do byte seguinte (se a letra tiver 1 byte)
    li   t1, 0x80                      # t1 = 0x80 (acima disso o byte é de letra acentuada)
    bltu t0, t1, pc_pronto             # se é menor que 0x80, é ASCII comum: o código é o próprio byte
    li   t1, 0xC2                      # t1 = 0xC2
    beq  t0, t1, pc_c2                 # se o byte é 0xC2, vou tratar
    li   t1, 0xC3                      # t1 = 0xC3
    beq  t0, t1, pc_c3                 # se o byte é 0xC3 (á, é, ç...), vou tratar
    li   t1, 0xCE                      # t1 = 0xCE
    beq  t0, t1, pc_ce                 # se o byte é 0xCE (Ω, Θ), vou tratar
    li   t1, 0xCF                      # t1 = 0xCF
    beq  t0, t1, pc_cf                 # se o byte é 0xCF (π), vou tratar
    li   t1, 0xE2                      # t1 = 0xE2
    beq  t0, t1, pc_e2                 # se o byte é 0xE2 (símbolos de 3 bytes), vou tratar
    li   t0, '?'                       # qualquer outra coisa vira '?'
    j    pc_pronto                     # vou para o fim
pc_c2:                                 # C2 xx -> xx       (², ³, °, ·)
    lbu  t0, 1(a0)                     # t0 = segundo byte, que já é o código da letra
    addi a1, a0, 2                     # a letra tem 2 bytes: a próxima fica 2 bytes depois
    j    pc_pronto                     # vou para o fim
pc_c3:                                 # C3 xx -> xx + 0x40 (á, é, ç, Ã...)
    lbu  t0, 1(a0)                     # t0 = segundo byte
    addi t0, t0, 0x40                  # somo 0x40: vira o código da letra (tabela Latin-1)
    addi a1, a0, 2                     # a letra tem 2 bytes: a próxima fica 2 bytes depois
    j    pc_pronto                     # vou para o fim
pc_ce:                                 # Ω (CE A9) e Θ (CE 98)
    lbu  t2, 1(a0)                     # t2 = segundo byte
    addi a1, a0, 2                     # a letra tem 2 bytes
    li   t0, 0x81                      # t0 = código da letra Ω na fonte
    li   t1, 0xA9                      # t1 = segundo byte de Ω
    beq  t2, t1, pc_pronto             # se é Ω, terminei
    li   t0, 0x82                      # t0 = código da letra Θ na fonte
    li   t1, 0x98                      # t1 = segundo byte de Θ
    beq  t2, t1, pc_pronto             # se é Θ, terminei
    li   t0, '?'                       # não conheço: vira '?'
    j    pc_pronto                     # vou para o fim
pc_cf:                                 # π (CF 80)
    addi a1, a0, 2                     # a letra tem 2 bytes
    li   t0, 0x84                      # t0 = código da letra π na fonte
    j    pc_pronto                     # vou para o fim
pc_e2:                                 # símbolos de 3 bytes: E2 b1 b2
    lbu  t2, 1(a0)                     # t2 = segundo byte
    lbu  t3, 2(a0)                     # t3 = terceiro byte
    addi a1, a0, 3                     # a letra tem 3 bytes
    slli t2, t2, 8                     # junto o segundo byte...
    or   t2, t2, t3                    # ...com o terceiro: t2 = b1 b2
    li   t0, 0x80                      # t0 = código de ∫ na fonte
    li   t1, 0x88AB                    # t1 = bytes de ∫
    beq  t2, t1, pc_pronto             # se é ∫, terminei
    li   t0, 0x83                      # t0 = código de √
    li   t1, 0x889A                    # t1 = bytes de √
    beq  t2, t1, pc_pronto             # se é √, terminei
    li   t0, 0x85                      # t0 = código de ∞
    li   t1, 0x889E                    # t1 = bytes de ∞
    beq  t2, t1, pc_pronto             # se é ∞, terminei
    li   t0, 0x86                      # t0 = código de →
    li   t1, 0x8692                    # t1 = bytes de →
    beq  t2, t1, pc_pronto             # se é →, terminei
    li   t0, 0x87                      # t0 = código de ≤
    li   t1, 0x89A4                    # t1 = bytes de ≤
    beq  t2, t1, pc_pronto             # se é ≤, terminei
    li   t0, 0x88                      # t0 = código de ≥
    li   t1, 0x89A5                    # t1 = bytes de ≥
    beq  t2, t1, pc_pronto             # se é ≥, terminei
    li   t0, '?'                       # não conheço: vira '?'
pc_pronto:
    mv   a0, t0                        # devolvo o código da letra em a0
    ret                                # volto (a1 já tem o endereço da próxima letra)


# --------------------------------------------------------------------------
# largura_linha: quantas letras tem a linha que começa em a0 (até '\n' ou o fim)
#   a0 = endereço  ->  a0 = número de letras
# --------------------------------------------------------------------------
largura_linha:
    addi sp, sp, -8                    # abro espaço de 8 bytes na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    li   s1, 0                         # s1 = contador de letras (começa em 0)
ll_loop:
    call proximo_caractere             # leio a próxima letra (a0 = código, a1 = endereço da seguinte)
    beqz a0, ll_fim                    # se o código é 0, o texto acabou
    li   t0, 10                        # t0 = 10 (código do '\n')
    beq  a0, t0, ll_fim                # se é '\n', a linha acabou
    addi s1, s1, 1                     # conto mais uma letra
    mv   a0, a1                        # a0 = endereço da próxima letra
    j    ll_loop                       # repito
ll_fim:
    mv   a0, s1                        # a0 = quantidade de letras
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_texto
#   a0 = endereço do texto (.string)
#   a1 = x  (ou CENTRO = -1 para centralizar cada linha na tela)
#   a2 = y
#   a3 = cor
#   a4 = destino (frame de vídeo ou buffer 'fundo')
#   a5 = escala (1 = normal, 2 = dobro, 3 = triplo)
# --------------------------------------------------------------------------
desenhar_texto:
    addi sp, sp, -40                   # abro espaço de 40 bytes na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2
    sw   s3, 12(sp)                    # guardo s3
    sw   s4, 16(sp)                    # guardo s4
    sw   s5, 20(sp)                    # guardo s5
    sw   s6, 24(sp)                    # guardo s6
    sw   s7, 28(sp)                    # guardo s7
    sw   s8, 32(sp)                    # guardo s8

    mv   s1, a0                        # s1 = texto
    mv   s2, a1                        # s2 = x do começo de cada linha (ou CENTRO)
    mv   s4, a2                        # s4 = y atual
    mv   s5, a3                        # s5 = cor
    mv   s6, a4                        # s6 = destino
    mv   s7, a5                        # s7 = escala
dt_nova_linha:
    mv   s3, s2                        # s3 = x atual (começa no x da linha)
    bgez s2, dt_letra                  # se x não é CENTRO (não é negativo), pulo a centralização
    mv   a0, s1                        # centralizar: a0 = começo da linha
    call largura_linha                 # a0 = quantas letras tem a linha
    li   t0, LARG_LETRA                # t0 = 6
    mul  t0, t0, s7                    # t0 = 6 * escala
    mul  t0, t0, a0                    # t0 = largura da linha em pixels
    li   s3, LARGURA_TELA              # s3 = 320
    sub  s3, s3, t0                    # s3 = 320 - largura da linha
    srai s3, s3, 1                     # s3 = (320 - largura) / 2: o x que deixa a linha no meio
dt_letra:
    mv   a0, s1                        # a0 = onde está a próxima letra do texto
    call proximo_caractere             # a0 = código da letra, a1 = endereço da seguinte
    mv   s1, a1                        # guardo o endereço da seguinte
    beqz a0, dt_fim                    # se o código é 0, o texto acabou
    li   t0, 10                        # t0 = 10 (código do '\n')
    bne  a0, t0, dt_desenha            # se não é '\n', vou desenhar a letra
    li   t0, ALT_LETRA                 # é '\n': t0 = 12
    mul  t0, t0, s7                    # t0 = 12 * escala
    add  s4, s4, t0                    # desço o y para a próxima linha
    j    dt_nova_linha                 # começo uma nova linha
dt_desenha:
    mv   a1, s3                        # a1 = x da letra
    mv   a2, s4                        # a2 = y da letra
    call desenhar_letra                # desenho a letra
    li   t0, LARG_LETRA                # t0 = 6
    mul  t0, t0, s7                    # t0 = 6 * escala
    add  s3, s3, t0                    # ando o x para a próxima letra
    j    dt_letra                      # repito
dt_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    lw   s3, 12(sp)                    # devolvo s3
    lw   s4, 16(sp)                    # devolvo s4
    lw   s5, 20(sp)                    # devolvo s5
    lw   s6, 24(sp)                    # devolvo s6
    lw   s7, 28(sp)                    # devolvo s7
    lw   s8, 32(sp)                    # devolvo s8
    addi sp, sp, 40                    # fecho o espaço da pilha
    ret                                # volto

# desenhar_letra: a0 = código, a1 = x, a2 = y; usa s5 = cor, s6 = destino, s7 = escala
# (só é chamada por desenhar_texto)
desenhar_letra:
    la   t0, fonte                     # t0 = começo da tabela da fonte
    li   t1, ALT_LETRA                 # t1 = 12 (bytes de cada letra)
    mul  t1, t1, a0                    # t1 = 12 * código da letra
    add  t0, t0, t1                    # t0 = endereço dos 12 bytes desta letra
    li   t1, 0                         # t1 = linha da letra (começa na 0)
dl_linha:
    lbu  t2, 0(t0)                     # t2 = byte desta linha (1 bit por pixel)
    beqz t2, dl_prox_linha             # se a linha está vazia, pulo
    li   t3, 0                         # t3 = coluna (0 = esquerda)
dl_coluna:
    li   t4, 4                         # t4 = 4
    sub  t4, t4, t3                    # t4 = 4 - coluna (qual bit olhar: a coluna 0 é o bit 4)
    srl  t4, t2, t4                    # empurro esse bit para a posição 0
    andi t4, t4, 1                     # fico só com ele: 1 = pixel aceso
    beqz t4, dl_prox_coluna            # se está apagado, não pinto
    # pixel aceso: pinta um quadrado escala x escala em (x + col*esc, y + lin*esc)
    mul  t5, t3, s7                    # t5 = coluna * escala
    add  t5, t5, a1                    # t5 = x do quadrado
    mul  t6, t1, s7                    # t6 = linha * escala
    add  t6, t6, a2                    # t6 = y do quadrado
    li   a3, 0                         # a3 = dy (linha dentro do quadrado)
dl_dy:
    add  a5, t6, a3                    # a5 = y na tela deste pedaço
    bltz a5, dl_dy_prox                # se está acima da tela, pulo
    li   a6, ALTURA_TELA               # a6 = 240
    bge  a5, a6, dl_dy_prox            # se está abaixo da tela, pulo
    li   a6, LARGURA_TELA              # a6 = 320
    mul  a5, a5, a6                    # a5 = y * 320
    add  a5, a5, s6                    # a5 = endereço do começo desta linha no destino
    li   a4, 0                         # a4 = dx (coluna dentro do quadrado)
dl_dx:
    add  a7, t5, a4                    # a7 = x na tela deste pixel
    bltz a7, dl_dx_prox                # se está fora da tela pela esquerda, pulo
    bge  a7, a6, dl_dx_prox            # se está fora da tela pela direita, pulo
    add  a7, a7, a5                    # a7 = endereço do pixel no destino
    sb   s5, 0(a7)                     # pinto o pixel com a cor
dl_dx_prox:
    addi a4, a4, 1                     # próximo dx
    blt  a4, s7, dl_dx                 # repito até completar a escala
dl_dy_prox:
    addi a3, a3, 1                     # próximo dy
    blt  a3, s7, dl_dy                 # repito até completar a escala
dl_prox_coluna:
    addi t3, t3, 1                     # próxima coluna da letra
    li   t4, 5                         # t4 = 5 colunas por letra
    blt  t3, t4, dl_coluna             # se ainda não fiz as 5, repito
dl_prox_linha:
    addi t0, t0, 1                     # próximo byte (próxima linha da letra)
    addi t1, t1, 1                     # próxima linha
    li   t4, ALT_LETRA                 # t4 = 12 linhas por letra
    blt  t1, t4, dl_linha              # se ainda não fiz as 12, repito
    ret                                # terminei a letra: volto


# --------------------------------------------------------------------------
# desenhar_texto_sombra: igual a desenhar_texto, com uma sombra preta embaixo
#   (a sombra fica 1 pixel x escala para a direita e para baixo)
# --------------------------------------------------------------------------
desenhar_texto_sombra:
    addi sp, sp, -28                   # abro espaço de 28 bytes na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   a0, 4(sp)                     # guardo os argumentos, porque desenhar_texto vai mexer neles
    sw   a1, 8(sp)                     # guardo x
    sw   a2, 12(sp)                    # guardo y
    sw   a3, 16(sp)                    # guardo a cor
    sw   a4, 20(sp)                    # guardo o destino
    sw   a5, 24(sp)                    # guardo a escala
    # sombra
    add  a2, a2, a5                    # desço o y da sombra (1 pixel * escala)
    li   a3, COR_PRETO                 # a cor da sombra é preto
    bltz a1, dts_centro                # se o x é CENTRO, trato diferente
    add  a1, a1, a5                    # desloco o x da sombra para a direita
    call desenhar_texto                # desenho a sombra
    j    dts_texto                     # vou desenhar o texto de verdade
dts_centro:                            # centralizado: desloca a sombra mudando só o y
    call desenhar_texto                # (fica embaixo; ainda dá o efeito)
dts_texto:
    lw   a0, 4(sp)                     # recupero o texto
    lw   a1, 8(sp)                     # recupero x
    lw   a2, 12(sp)                    # recupero y
    lw   a3, 16(sp)                    # recupero a cor
    lw   a4, 20(sp)                    # recupero o destino
    lw   a5, 24(sp)                    # recupero a escala
    call desenhar_texto                # desenho o texto na cor de verdade, por cima da sombra
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    addi sp, sp, 28                    # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# preencher_retangulo: pinta um retângulo de uma cor só (com recorte na tela)
#   a0 = x   a1 = y   a2 = largura   a3 = altura   a4 = cor   a5 = destino
# --------------------------------------------------------------------------
preencher_retangulo:
    add  t0, a0, a2                    # t0 = x final (não incluso) = x + largura
    add  t1, a1, a3                    # t1 = y final (não incluso) = y + altura
    bgez a0, pr_x0                     # se x não é negativo, pulo
    li   a0, 0                         # senão, x = 0 (corto o que sai pela esquerda)
pr_x0:
    bgez a1, pr_y0                     # se y não é negativo, pulo
    li   a1, 0                         # senão, y = 0 (corto o que sai por cima)
pr_y0:
    li   t2, LARGURA_TELA              # t2 = 320
    ble  t0, t2, pr_x1                 # se x final cabe, pulo
    mv   t0, t2                        # senão, x final = 320 (corto pela direita)
pr_x1:
    li   t2, ALTURA_TELA               # t2 = 240
    ble  t1, t2, pr_y1                 # se y final cabe, pulo
    mv   t1, t2                        # senão, y final = 240 (corto por baixo)
pr_y1:
    bge  a0, t0, pr_fim                # se não sobrou largura, não há o que pintar
    bge  a1, t1, pr_fim                # se não sobrou altura, não há o que pintar
pr_linha:
    li   t2, LARGURA_TELA              # t2 = 320
    mul  t3, a1, t2                    # t3 = y * 320
    add  t3, t3, a5                    # t3 = endereço do começo desta linha no destino
    add  t4, t3, t0                    # t4 = endereço do fim da linha pintada
    add  t3, t3, a0                    # t3 = endereço do primeiro pixel a pintar
pr_px:
    sb   a4, 0(t3)                     # pinto um pixel
    addi t3, t3, 1                     # próximo pixel
    blt  t3, t4, pr_px                 # se não cheguei no fim da linha, repito
    addi a1, a1, 1                     # próxima linha
    blt  a1, t1, pr_linha              # se ainda não terminei as linhas, repito
pr_fim:
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_painel: retângulo com borda (caixa de texto)
#   a0 = x   a1 = y   a2 = largura   a3 = altura   a4 = cor do fundo
#   a5 = destino   a6 = cor da borda
#   São 3 retângulos: contorno preto, borda colorida e o miolo.
# --------------------------------------------------------------------------
desenhar_painel:
    addi sp, sp, -32                   # abro espaço de 32 bytes na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   a0, 4(sp)                     # guardo x
    sw   a1, 8(sp)                     # guardo y
    sw   a2, 12(sp)                    # guardo a largura
    sw   a3, 16(sp)                    # guardo a altura
    sw   a4, 20(sp)                    # guardo a cor do fundo
    sw   a5, 24(sp)                    # guardo o destino
    sw   a6, 28(sp)                    # guardo a cor da borda
    li   a4, COR_PRETO                 # 1o retângulo: contorno preto
    call preencher_retangulo           # pinto o retângulo inteiro de preto
    lw   a0, 4(sp)                     # 2o retângulo: borda colorida; recupero x
    lw   a1, 8(sp)                     # recupero y
    lw   a2, 12(sp)                    # recupero a largura
    lw   a3, 16(sp)                    # recupero a altura
    addi a0, a0, 1                     # entro 1 pixel para a direita
    addi a1, a1, 1                     # entro 1 pixel para baixo
    addi a2, a2, -2                    # largura 2 pixels menor
    addi a3, a3, -2                    # altura 2 pixels menor
    lw   a4, 28(sp)                    # a4 = cor da borda
    lw   a5, 24(sp)                    # a5 = destino
    call preencher_retangulo           # pinto o retângulo da borda
    lw   a0, 4(sp)                     # 3o retângulo: o miolo; recupero x
    lw   a1, 8(sp)                     # recupero y
    lw   a2, 12(sp)                    # recupero a largura
    lw   a3, 16(sp)                    # recupero a altura
    addi a0, a0, 3                     # entro 3 pixels para a direita
    addi a1, a1, 3                     # entro 3 pixels para baixo
    addi a2, a2, -6                    # largura 6 pixels menor
    addi a3, a3, -6                    # altura 6 pixels menor
    lw   a4, 20(sp)                    # a4 = cor do fundo
    lw   a5, 24(sp)                    # a5 = destino
    call preencher_retangulo           # pinto o miolo
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    addi sp, sp, 32                    # fecho o espaço da pilha
    ret                                # volto
