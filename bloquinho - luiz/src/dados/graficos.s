############################################################################
#  GRÁFICOS DA DEMO (desenhados em texto: 1 letra = 1 pixel ou 1 bloco)
#
#  Mesmo formato do jogo original:
#    imagem:  .word largura, altura  +  1 letra por pixel (linha a linha)
#    paleta:  pares  letra, cor  terminados em 0
#    mapa:    .word colunas, linhas  +  1 letra por bloco ('.' = vazio)
#  montar_desenhos (rotinas/desenhos.s) troca as letras pelas cores/números
#  quando a demo abre.
#
#  Cores (BBGGGRRR): P = cinza dos prédios, G = verde dos arbustos,
#  O = ocre das plataformas, L = laranja do chão, R = vermelho do jogador,
#  N = branco das nuvens, '.' = transparente.
############################################################################

.data                                  # área de dados

# ---- paleta única da demo ----
pal_demo:
.byte '.',0xC7, 'P',0xAD, 'G',0x29, 'O',0x1C   # . transparente, P cinza, G verde, O ocre
.byte 'L',0x26, 'R',0x07, 'N',0xFF, 0          # L laranja, R vermelho, N branco, 0 = fim
.align 2                               # alinho em 4 bytes (a imagem começa com .word)

img_bloco_predio:                       # bloco 1: parede de prédio (cinza)
.word 16, 16                        # largura 16, altura 16
.ascii "PPPPPPPPPPPPPPPP"   # linha 0
.ascii "PPPPPPPPPPPPPPPP"   # linha 1
.ascii "PPPPPPPPPPPPPPPP"   # linha 2
.ascii "PPPPPPPPPPPPPPPP"   # linha 3
.ascii "PPPPPPPPPPPPPPPP"   # linha 4
.ascii "PPPPPPPPPPPPPPPP"   # linha 5
.ascii "PPPPPPPPPPPPPPPP"   # linha 6
.ascii "PPPPPPPPPPPPPPPP"   # linha 7
.ascii "PPPPPPPPPPPPPPPP"   # linha 8
.ascii "PPPPPPPPPPPPPPPP"   # linha 9
.ascii "PPPPPPPPPPPPPPPP"   # linha 10
.ascii "PPPPPPPPPPPPPPPP"   # linha 11
.ascii "PPPPPPPPPPPPPPPP"   # linha 12
.ascii "PPPPPPPPPPPPPPPP"   # linha 13
.ascii "PPPPPPPPPPPPPPPP"   # linha 14
.ascii "PPPPPPPPPPPPPPPP"   # linha 15
.align 2                               # alinho em 4 bytes para o próximo desenho

img_bloco_arbusto:                       # bloco 2: arbusto (verde)
.word 16, 16                        # largura 16, altura 16
.ascii "GGGGGGGGGGGGGGGG"   # linha 0
.ascii "GGGGGGGGGGGGGGGG"   # linha 1
.ascii "GGGGGGGGGGGGGGGG"   # linha 2
.ascii "GGGGGGGGGGGGGGGG"   # linha 3
.ascii "GGGGGGGGGGGGGGGG"   # linha 4
.ascii "GGGGGGGGGGGGGGGG"   # linha 5
.ascii "GGGGGGGGGGGGGGGG"   # linha 6
.ascii "GGGGGGGGGGGGGGGG"   # linha 7
.ascii "GGGGGGGGGGGGGGGG"   # linha 8
.ascii "GGGGGGGGGGGGGGGG"   # linha 9
.ascii "GGGGGGGGGGGGGGGG"   # linha 10
.ascii "GGGGGGGGGGGGGGGG"   # linha 11
.ascii "GGGGGGGGGGGGGGGG"   # linha 12
.ascii "GGGGGGGGGGGGGGGG"   # linha 13
.ascii "GGGGGGGGGGGGGGGG"   # linha 14
.ascii "GGGGGGGGGGGGGGGG"   # linha 15
.align 2                               # alinho em 4 bytes para o próximo desenho

img_bloco_plataforma:                       # bloco 3: plataforma (só a metade de cima)
.word 16, 16                        # largura 16, altura 16
.ascii "OOOOOOOOOOOOOOOO"   # linha 0
.ascii "OOOOOOOOOOOOOOOO"   # linha 1
.ascii "OOOOOOOOOOOOOOOO"   # linha 2
.ascii "OOOOOOOOOOOOOOOO"   # linha 3
.ascii "OOOOOOOOOOOOOOOO"   # linha 4
.ascii "OOOOOOOOOOOOOOOO"   # linha 5
.ascii "OOOOOOOOOOOOOOOO"   # linha 6
.ascii "OOOOOOOOOOOOOOOO"   # linha 7
.ascii "................"   # linha 8
.ascii "................"   # linha 9
.ascii "................"   # linha 10
.ascii "................"   # linha 11
.ascii "................"   # linha 12
.ascii "................"   # linha 13
.ascii "................"   # linha 14
.ascii "................"   # linha 15
.align 2                               # alinho em 4 bytes para o próximo desenho

img_bloco_chao:                       # bloco 4: chão (laranja)
.word 16, 16                        # largura 16, altura 16
.ascii "LLLLLLLLLLLLLLLL"   # linha 0
.ascii "LLLLLLLLLLLLLLLL"   # linha 1
.ascii "LLLLLLLLLLLLLLLL"   # linha 2
.ascii "LLLLLLLLLLLLLLLL"   # linha 3
.ascii "LLLLLLLLLLLLLLLL"   # linha 4
.ascii "LLLLLLLLLLLLLLLL"   # linha 5
.ascii "LLLLLLLLLLLLLLLL"   # linha 6
.ascii "LLLLLLLLLLLLLLLL"   # linha 7
.ascii "LLLLLLLLLLLLLLLL"   # linha 8
.ascii "LLLLLLLLLLLLLLLL"   # linha 9
.ascii "LLLLLLLLLLLLLLLL"   # linha 10
.ascii "LLLLLLLLLLLLLLLL"   # linha 11
.ascii "LLLLLLLLLLLLLLLL"   # linha 12
.ascii "LLLLLLLLLLLLLLLL"   # linha 13
.ascii "LLLLLLLLLLLLLLLL"   # linha 14
.ascii "LLLLLLLLLLLLLLLL"   # linha 15
.align 2                               # alinho em 4 bytes para o próximo desenho

img_jogador:                       # o jogador: retângulo vermelho 12 x 28
.word 12, 28                        # largura 12, altura 28
.ascii "RRRRRRRRRRRR"   # linha 0
.ascii "RRRRRRRRRRRR"   # linha 1
.ascii "RRRRRRRRRRRR"   # linha 2
.ascii "RRRRRRRRRRRR"   # linha 3
.ascii "RRRRRRRRRRRR"   # linha 4
.ascii "RRRRRRRRRRRR"   # linha 5
.ascii "RRRRRRRRRRRR"   # linha 6
.ascii "RRRRRRRRRRRR"   # linha 7
.ascii "RRRRRRRRRRRR"   # linha 8
.ascii "RRRRRRRRRRRR"   # linha 9
.ascii "RRRRRRRRRRRR"   # linha 10
.ascii "RRRRRRRRRRRR"   # linha 11
.ascii "RRRRRRRRRRRR"   # linha 12
.ascii "RRRRRRRRRRRR"   # linha 13
.ascii "RRRRRRRRRRRR"   # linha 14
.ascii "RRRRRRRRRRRR"   # linha 15
.ascii "RRRRRRRRRRRR"   # linha 16
.ascii "RRRRRRRRRRRR"   # linha 17
.ascii "RRRRRRRRRRRR"   # linha 18
.ascii "RRRRRRRRRRRR"   # linha 19
.ascii "RRRRRRRRRRRR"   # linha 20
.ascii "RRRRRRRRRRRR"   # linha 21
.ascii "RRRRRRRRRRRR"   # linha 22
.ascii "RRRRRRRRRRRR"   # linha 23
.ascii "RRRRRRRRRRRR"   # linha 24
.ascii "RRRRRRRRRRRR"   # linha 25
.ascii "RRRRRRRRRRRR"   # linha 26
.ascii "RRRRRRRRRRRR"   # linha 27
.align 2                               # alinho em 4 bytes para o próximo desenho

img_nuvem:                       # nuvem em degraus (48 x 12)
.word 48, 12                        # largura 48, altura 12
.ascii "................NNNNNNNNNNNNNNNN................"   # linha 0
.ascii "................NNNNNNNNNNNNNNNN................"   # linha 1
.ascii "................NNNNNNNNNNNNNNNN................"   # linha 2
.ascii "................NNNNNNNNNNNNNNNN................"   # linha 3
.ascii "........NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN........"   # linha 4
.ascii "........NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN........"   # linha 5
.ascii "........NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN........"   # linha 6
.ascii "........NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN........"   # linha 7
.ascii "NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN"   # linha 8
.ascii "NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN"   # linha 9
.ascii "NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN"   # linha 10
.ascii "NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN"   # linha 11
.align 2                               # alinho em 4 bytes para o próximo desenho

mapa_predios:                       # prédios do fundo (andam na metade da velocidade)
.word 60, 15                        # 60 colunas, 15 linhas (960 x 240 pixels)
.ascii "............................................................"   # linha  0 (y = 0)
.ascii "............................................................"   # linha  1 (y = 16)
.ascii "............................................................"   # linha  2 (y = 32)
.ascii "............................................................"   # linha  3 (y = 48)
.ascii "................................1111........................"   # linha  4 (y = 64)
.ascii "......1111.........1111.........1111.........1111..........."   # linha  5 (y = 80)
.ascii "1111..1111.........1111..11111..1111..11111..1111.........11"   # linha  6 (y = 96)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha  7 (y = 112)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha  8 (y = 128)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha  9 (y = 144)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha 10 (y = 160)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha 11 (y = 176)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha 12 (y = 192)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha 13 (y = 208)
.ascii "1111..1111..11111..1111..11111..1111..11111..1111..11111..11"   # linha 14 (y = 224)
.align 2                               # alinho em 4 bytes

mapa_mundo:                       # mundo da frente: 2 = arbusto, 3 = plataforma, 4 = chão
.word 60, 15                        # 60 colunas, 15 linhas (960 x 240 pixels)
.ascii "............................................................"   # linha  0 (y = 0)
.ascii "............................................................"   # linha  1 (y = 16)
.ascii "............................................................"   # linha  2 (y = 32)
.ascii "............................................................"   # linha  3 (y = 48)
.ascii "............................................................"   # linha  4 (y = 64)
.ascii "............................................................"   # linha  5 (y = 80)
.ascii "............................................................"   # linha  6 (y = 96)
.ascii "............................................................"   # linha  7 (y = 112)
.ascii "............................3333.........................333"   # linha  8 (y = 128)
.ascii "..............333...........................333............."   # linha  9 (y = 144)
.ascii "......333............33.............333............333......"   # linha 10 (y = 160)
.ascii "...22.....222.....22.....222.....22.....222.....22.....222.."   # linha 11 (y = 176)
.ascii "...22.....222.....22.....222.....22.....222.....22.....222.."   # linha 12 (y = 192)
.ascii "444444444444444444444444444444444444444444444444444444444444"   # linha 13 (y = 208)
.ascii "444444444444444444444444444444444444444444444444444444444444"   # linha 14 (y = 224)
.align 2                               # alinho em 4 bytes

# ---- número do bloco -> imagem (usado por desenhar_mapa) ----
blocos:
.word 0                                # bloco 0: vazio (não desenha)
.word img_bloco_predio                 # bloco 1
.word img_bloco_arbusto                # bloco 2
.word img_bloco_plataforma             # bloco 3
.word img_bloco_chao                   # bloco 4

# ---- o que montar_desenhos precisa traduzir ----
tabela_desenhos:                       # pares (imagem, paleta), termina com 0
.word img_bloco_predio, pal_demo       # bloco 1
.word img_bloco_arbusto, pal_demo      # bloco 2
.word img_bloco_plataforma, pal_demo   # bloco 3
.word img_bloco_chao, pal_demo         # bloco 4
.word img_jogador, pal_demo            # jogador
.word img_nuvem, pal_demo              # nuvem
.word 0                                # fim

tabela_mapas:                          # mapas, termina com 0
.word mapa_predios                     # prédios do fundo
.word mapa_mundo                       # mundo da frente
.word 0                                # fim
