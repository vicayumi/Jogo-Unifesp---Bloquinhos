# Uma sala: 0 vazio, 1 piso, 2 espinho, 3 curto-circuito.

.data                                   # início dos dados do programa
.align 2                                # alinha os dados em endereços múltiplos de quatro
mapa_atual:                             # base do mapa com dois campos de cabeçalho seguidos das células
    .word 20, 15                        # 8 bytes: largura e altura
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 0 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 1 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 2 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 3 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 4 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 5 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 6 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 7 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 8 da grade, vazia
    .byte 0,0,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 9 da grade, plataforma
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 10 da grade, vazia
    .byte 0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0 # linha 11 da grade, parede baixa
    .byte 1,1,1,1,1,1,1,1,1,2,2,1,1,3,3,1,1,1,1,1 # linha 12 da grade, piso com espinhos e curto-circuito
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 13 da grade, vazia
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 # linha 14 da grade, vazia
bloco_solido: .byte 0, 1, 1, 1          # vazio, piso, espinho, curto
cor_bloco:    .byte 0, 0x93, 0x17, 0x3f # tabela de cores em bytes por ID de bloco
