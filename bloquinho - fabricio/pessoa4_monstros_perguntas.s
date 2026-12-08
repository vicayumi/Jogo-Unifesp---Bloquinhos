# MONSTROS E PERGUNTAS  (versao SIMPLES, so com quadrados)
#
#
#  O QUE TEM NESTE ARQUIVO
#  -----------------------
#  PARTE 1 - MONSTROS            (a parte da Pessoa 4)
#     iniciar_monstros    copia a lista da fase para o vetor 'monstros'
#     atualizar_monstros  percorre o vetor e chama o comportamento de cada um
#     monstro_andar       anda no chao, vira na parede ou na beirada
#     monstro_pular       anda e pula de tempos em tempos (gravidade propria)
#     monstro_voar        voa em onda (usa a tabela_onda)
#     monstro_persegue    DESAFIO: anda na direcao do estudante (menos de 100 px)
#     colidir_monstros    pisao (monstro morre) ou dano (estudante perde vida)
#     desenhar_monstros   desenha cada monstro como um quadrado colorido
#
#  PARTE 2 - PERGUNTAS DO CHEFAO (a parte da Pessoa 4)
#     iniciar_pergunta    sorteia uma pergunta SEM REPETIR (1 bit por pergunta)
#     estado_pergunta     espera a tecla 1, 2, 3 ou 4 e mostra certo/errado
#     resposta_certa      compara a alternativa escolhida com a certa
#     desenhar_tela_pergunta   desenha o painel com o texto
#
#  CONTROLES:  A / D = andar     W ou ESPACO = pular     P = abrir pergunta
#              1 2 3 4 = responder     ENTER = pular a espera     ESC = sair
#  O chefao e o quadrado cinza da direita: encostar nele abre a pergunta.
#  Acertar tira 1 vida do chefao (3 no total). Errar tira 1 coracao seu.
#
#  CORES: cada cor e 1 byte no formato BBGGGRRR (2 bits de azul, 3 de verde,
#  3 de vermelho). Ex.: 0x07 = vermelho puro, 0x38 = verde puro.
############################################################################

# - Constantes
.eqv LARGURA_TELA     320
.eqv TAMANHO_TELA     76800          # 320 * 240
.eqv VIDEO_FRAME0     0xFF000000     # o jogo tem 2 telas (frames): 0xFF000000 e 0xFF100000
.eqv SELETOR_FRAME    0xFF200604     # escreve 0 ou 1 aqui para escolher qual tela aparece
.eqv MAPA_TECLAS      0xFF200520     # 1 bit por tecla (indice = scancode)
.eqv MS_POR_QUADRO    16             # ~60 quadros por segundo

# teclas (scancodes)
.eqv SC_ESC           1
.eqv SC_1             2
.eqv SC_2             3
.eqv SC_3             4
.eqv SC_4             5
.eqv SC_W             17
.eqv SC_P             25
.eqv SC_ENTER         28
.eqv SC_A             30
.eqv SC_D             32
.eqv SC_ESPACO        57

# cores
.eqv COR_CEU          0xE0
.eqv COR_CHAO         0x1D
.eqv COR_PLATAFORMA   0x13
.eqv COR_BRANCO       0xFF
.eqv COR_VERMELHO     0x07
.eqv COR_AMARELO      0x3F
.eqv COR_CHEFE        0x49
.eqv COR_PAINEL       0x80           # azul escuro do painel de pergunta
.eqv COR_VERDE        0x38
.eqv COR_VERDE_ESCURO 0x10
.eqv COR_VERMELHO_ESCURO 0x03
# texto = cor da letra (byte de baixo) + cor do fundo da letra (byte de cima)
.eqv TXT_BRANCO       0x80FF         # letra branca, fundo = painel
.eqv TXT_AMARELO      0x803F
.eqv TXT_CINZA        0x80B6
.eqv TXT_VERDE        0x8038
.eqv TXT_VERMELHO     0x8017

# mundo
.eqv CHAO_Y           208            # o chao comeca nesta linha de pixels
.eqv PLAT_X0          128            # plataforma: x de 128 ate 207, y de 160 ate 167
.eqv PLAT_X1          208
.eqv PLAT_Y0          160
.eqv PLAT_Y1          168

# estudante (12 x 20 pixels)
.eqv EST_W            12
.eqv EST_H            20
.eqv VEL_ANDAR        2              # pixels por quadro
.eqv FORCA_PULO       11             # sobe 55 pixels
.eqv GRAVIDADE        1              # a velocidade de queda aumenta 1 por quadro
.eqv VEL_QUEDA_MAX    8
.eqv QUIQUE_PISAO     8              # impulso para cima ao pisar num monstro
.eqv VIDAS_INICIAIS   3
.eqv INVULN_QUADROS   90             # 1,5 s sem tomar dano depois de levar dano

# chefao (24 x 32 pixels)
.eqv CHEFE_X          280
.eqv CHEFE_Y          176
.eqv CHEFE_X1         303            # ultimo pixel (x + 23)
.eqv CHEFE_Y1         207            # ultimo pixel (y + 31)
.eqv CHEFE_VIDAS      3

# monstros
.eqv MAX_MONSTROS     8
.eqv TAM_MONSTRO      48             # bytes de cada monstro no vetor
.eqv COMP_ANDA        0
.eqv COMP_PULA        1
.eqv COMP_VOA         2
.eqv COMP_PERSEGUE    3              # desafio
.eqv TIPO_VERDE       0              # tipos = posicao nas tabelas cores_monstros / sons_monstros
.eqv TIPO_AMARELO     1
.eqv TIPO_ROXO        2
.eqv TIPO_LARANJA     3
.eqv MONSTRO_PULO_FORCA 8            # pulo de 28 pixels
.eqv MONSTRO_PULO_INTERVALO 60       # pula a cada 60 quadros no chao
.eqv MONSTRO_GRAVIDADE 1
.eqv PERSEGUE_DIST    100            # pixels

# perguntas
.eqv TAM_PERGUNTA     24             # 6 words: enunciado, 4 alternativas, certa
.eqv PERGUNTA_RESULTADO 120          # 2 segundos mostrando certo/errado
.eqv ESTADO_JOGANDO   0
.eqv ESTADO_PERGUNTA  1

# ------------------------------ variaveis ---------------------------------
.data
.align 2
estado_jogo:      .word 0              # 0 = jogando, 1 = tela de pergunta
quadro_inicio:    .word 0
frame_visivel:    .word 0              # qual das 2 telas esta aparecendo (0 ou 1)
semente:          .word 12345          # do gerador de numeros aleatorios

jogador_x:        .word 0
jogador_y:        .word 0
jogador_vy:       .word 0              # velocidade vertical (negativo = subindo)
jogador_vidas:    .word 0
jogador_invuln:   .word 0              # quadros que faltam de invencibilidade
chefe_vidas:      .word 0

# ---- monstros ----
# Cada monstro ocupa 48 bytes (TAM_MONSTRO):
#   +0 x      +4 y        +8 direcao (1 ou -1)   +12 vivo (1/0)
#   +16 tipo  +20 comportamento   +24 vy (queda/pulo)   +28 (nao usado aqui)
#   +32 contador (pulo/onda)      +36 y base (voadores)  +40, +44 (nao usados aqui)
# (+28, +40 e +44 existem no jogo completo: resto de pixel e "ja apareceu na tela")
monstros_total:   .word 0
monstros:         .space 384           # MAX_MONSTROS * TAM_MONSTRO

# onda dos monstros voadores: 32 valores entre -10 e 10 (com sinal!)
tabela_onda: .byte 0,2,4,6,7,8,9,10,10,10,9,8,7,6,4,2,0,-2,-4,-6,-7,-8,-9,-10,-10,-10,-9,-8,-7,-6,-4,-2
.align 2

# tabelas por tipo: o tipo e o INDICE da tabela (tipo * 4 bytes, porque cada item e 1 word)
cores_monstros:   .word 0x38, 0x3F, 0xC5, 0x1F     # verde, amarelo, roxo, laranja
sons_monstros:    .word 60, 72, 84, 48             # nota MIDI de cada tipo (toca no pisao)

# lista dos monstros da fase: quantidade, depois 4 words por monstro
#   tipo, comportamento, coluna, linha        (1 coluna/linha = 16 pixels)
# O chao fica na linha 13 (y = 208), entao um monstro no chao esta na linha 12.
lista_fase:
.word 5
.word TIPO_VERDE,   COMP_ANDA,     5, 12     # anda no chao
.word TIPO_VERDE,   COMP_ANDA,     9,  9     # anda em cima da plataforma
.word TIPO_AMARELO, COMP_PULA,    12, 12     # pula
.word TIPO_ROXO,    COMP_VOA,     15,  6     # voa em onda
.word TIPO_LARANJA, COMP_PERSEGUE, 14, 12    # DESAFIO: persegue o estudante

# ---- perguntas ----
perguntas_usadas: .word 0              # 1 bit por pergunta ja feita
pergunta_atual:   .word 0              # endereco da pergunta sorteada
pergunta_fase:    .word 0              # 0 = esperando resposta, 1 = mostrando resultado
pergunta_escolha: .word 0              # alternativa escolhida (0 a 3)
pergunta_timer:   .word 0
teclas_alt:       .word SC_1, SC_2, SC_3, SC_4
rotulos_alt:      .word txt_1, txt_2, txt_3, txt_4

txt_1:        .string "1-"
txt_2:        .string "2-"
txt_3:        .string "3-"
txt_4:        .string "4-"
txt_titulo:   .string "O CHEFAO PERGUNTA:"
txt_ajuda:    .string "Responda com 1, 2, 3 ou 4"
txt_certo:    .string "CERTO! O chefao perdeu 1 vida"
txt_errado:   .string "ERRADO! Voce perdeu 1 coracao"
.align 2                               # depois de .string sempre realinhar (words precisam de endereco multiplo de 4)

# fonte: 64 letras (codigos 32 a 95), 8 bytes cada (1 byte por linha da letra)
fonte:
.byte 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00   # ' '
.byte 0x20,0x20,0x20,0x20,0x20,0x00,0x20,0x00   # '!'
.byte 0x50,0x50,0x00,0x00,0x00,0x00,0x00,0x00   # '"'
.byte 0x28,0x28,0xF8,0x50,0xF8,0x50,0x70,0x00   # '#'
.byte 0x20,0x70,0x60,0x70,0x38,0x38,0x70,0x20   # '$'
.byte 0x60,0xA0,0x68,0x20,0x18,0x18,0x18,0x00   # '%'
.byte 0x70,0x40,0x60,0x60,0xF8,0xD8,0x78,0x00   # '&'
.byte 0x20,0x20,0x00,0x00,0x00,0x00,0x00,0x00   # '''
.byte 0x20,0x20,0x20,0x20,0x20,0x20,0x10,0x00   # '('
.byte 0x20,0x30,0x30,0x30,0x30,0x20,0x20,0x00   # ')'
.byte 0x20,0x70,0x70,0x20,0x00,0x00,0x00,0x00   # '*'
.byte 0x00,0x00,0x20,0x20,0xF8,0x20,0x20,0x00   # '+'
.byte 0x00,0x00,0x00,0x00,0x00,0x20,0x20,0x20   # ','
.byte 0x00,0x00,0x00,0x00,0x70,0x00,0x00,0x00   # '-'
.byte 0x00,0x00,0x00,0x00,0x00,0x30,0x30,0x00   # '.'
.byte 0x08,0x10,0x10,0x20,0x20,0x40,0x40,0x00   # '/'
.byte 0x70,0x58,0x58,0x78,0x58,0x58,0x70,0x00   # '0'
.byte 0x70,0x30,0x30,0x30,0x30,0x30,0x78,0x00   # '1'
.byte 0x70,0x18,0x18,0x10,0x20,0x40,0xF8,0x00   # '2'
.byte 0x70,0x18,0x18,0x30,0x18,0x18,0xF0,0x00   # '3'
.byte 0x10,0x30,0x50,0x50,0xF8,0x10,0x10,0x00   # '4'
.byte 0x70,0x40,0x40,0x70,0x18,0x18,0x70,0x00   # '5'
.byte 0x38,0x40,0x40,0x70,0x58,0x58,0x70,0x00   # '6'
.byte 0x78,0x18,0x10,0x30,0x30,0x20,0x60,0x00   # '7'
.byte 0x70,0x58,0x58,0x70,0x58,0x58,0x70,0x00   # '8'
.byte 0x70,0x58,0xD8,0x78,0x18,0x18,0x70,0x00   # '9'
.byte 0x00,0x00,0x30,0x30,0x00,0x30,0x30,0x00   # ':'
.byte 0x00,0x00,0x30,0x30,0x00,0x30,0x20,0x20   # ';'
.byte 0x00,0x00,0x08,0x70,0xC0,0x70,0x08,0x00   # '<'
.byte 0x00,0x00,0x00,0xF8,0x00,0xF8,0x00,0x00   # '='
.byte 0x00,0x00,0xC0,0x70,0x18,0x70,0xC0,0x00   # '>'
.byte 0x30,0x58,0x10,0x30,0x20,0x00,0x20,0x00   # '?'
.byte 0x00,0x70,0x48,0xB8,0xA8,0xA8,0xB8,0x40   # '@'
.byte 0x30,0x70,0x70,0x50,0x78,0xC8,0xC8,0x00   # 'A'
.byte 0xF0,0xD8,0xD8,0xF0,0xC8,0xC8,0xF8,0x00   # 'B'
.byte 0x30,0x60,0x40,0x40,0x40,0x60,0x30,0x00   # 'C'
.byte 0x70,0x58,0x48,0x48,0x48,0x58,0x70,0x00   # 'D'
.byte 0x78,0x40,0x40,0x78,0x40,0x40,0x78,0x00   # 'E'
.byte 0x78,0x40,0x40,0x78,0x40,0x40,0x40,0x00   # 'F'
.byte 0x30,0x40,0x40,0xC0,0x58,0x48,0x38,0x00   # 'G'
.byte 0x58,0x58,0x58,0x78,0x58,0x58,0x58,0x00   # 'H'
.byte 0x78,0x20,0x20,0x20,0x20,0x20,0x78,0x00   # 'I'
.byte 0x78,0x18,0x18,0x18,0x10,0x10,0x70,0x00   # 'J'
.byte 0xD8,0xD0,0xF0,0xF0,0xD0,0xD8,0xC8,0x00   # 'K'
.byte 0x40,0x40,0x40,0x40,0x40,0x40,0x78,0x00   # 'L'
.byte 0xD8,0xD8,0xF8,0xF8,0xE8,0xC8,0xC8,0x00   # 'M'
.byte 0xC8,0xE8,0xE8,0xE8,0xD8,0xD8,0xD8,0x00   # 'N'
.byte 0x70,0x58,0xC8,0xC8,0xC8,0x58,0x70,0x00   # 'O'
.byte 0x70,0x58,0x58,0x70,0x40,0x40,0x40,0x00   # 'P'
.byte 0x70,0x58,0xC8,0xC8,0xC8,0x58,0x70,0x10   # 'Q'
.byte 0x70,0x58,0x58,0x70,0x50,0x58,0x48,0x00   # 'R'
.byte 0x70,0x40,0x40,0x70,0x18,0x18,0x70,0x00   # 'S'
.byte 0xF8,0x20,0x20,0x20,0x20,0x20,0x20,0x00   # 'T'
.byte 0xC8,0xC8,0xC8,0xC8,0xC8,0x58,0x70,0x00   # 'U'
.byte 0xC8,0x58,0x58,0x50,0x70,0x70,0x30,0x00   # 'V'
.byte 0x88,0x88,0xA8,0xF8,0xF8,0x58,0x58,0x00   # 'W'
.byte 0xC8,0x58,0x70,0x30,0x70,0x58,0xC8,0x00   # 'X'
.byte 0xC8,0x58,0x70,0x30,0x20,0x20,0x20,0x00   # 'Y'
.byte 0x78,0x18,0x30,0x30,0x60,0x40,0xF8,0x00   # 'Z'
.byte 0x20,0x20,0x20,0x20,0x20,0x20,0x30,0x00   # '['
.byte 0x40,0x40,0x20,0x20,0x10,0x10,0x08,0x00   # '\'
.byte 0x30,0x30,0x30,0x30,0x30,0x30,0x70,0x00   # ']'
.byte 0x30,0x58,0x00,0x00,0x00,0x00,0x00,0x00   # '^'
.byte 0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00   # '_'
.align 2

# Cada pergunta = 6 words (24 bytes): enunciado, alt 1, alt 2, alt 3, alt 4, certa (0 a 3)
# Para ACRESCENTAR uma pergunta: escreva os .string dela, ponha uma linha nova
# aqui embaixo e some 1 na quantidade. Nenhuma rotina precisa mudar.
# (maximo 31 perguntas, porque a mascara de "ja usadas" cabe numa word de 32 bits)
perguntas_aoc:
.word 6
.word pg1, pg1a, pg1b, pg1c, pg1d, 1
.word pg2, pg2a, pg2b, pg2c, pg2d, 2
.word pg3, pg3a, pg3b, pg3c, pg3d, 1
.word pg4, pg4a, pg4b, pg4c, pg4d, 2
.word pg5, pg5a, pg5b, pg5c, pg5d, 2
.word pg6, pg6a, pg6b, pg6c, pg6d, 0

pg1:  .string "Quantos bits tem 1 byte?"
pg1a: .string "4"
pg1b: .string "8"
pg1c: .string "16"
pg1d: .string "32"
pg2:  .string "Qual registrador vale sempre 0?"
pg2a: .string "ra"
pg2b: .string "sp"
pg2c: .string "zero"
pg2d: .string "t0"
pg3:  .string "Qual instrucao soma dois regs?"
pg3a: .string "sub"
pg3b: .string "add"
pg3c: .string "lw"
pg3d: .string "beq"
pg4:  .string "Qual instrucao le 1 word?"
pg4a: .string "sw"
pg4b: .string "lb"
pg4c: .string "lw"
pg4d: .string "li"
pg5:  .string "Quantos bytes tem 1 word no RV32?"
pg5a: .string "1"
pg5b: .string "2"
pg5c: .string "4"
pg5d: .string "8"
pg6:  .string "Qual instrucao desvia se igual?"
pg6a: .string "beq"
pg6b: .string "bne"
pg6c: .string "jal"
pg6d: .string "slt"
.align 2


############################################################################
#                           PROGRAMA PRINCIPAL
############################################################################
.text
main:
    call misturar_semente
    call iniciar_jogo

loop_jogo:
    csrr t0, time                      # relogio em ms (marca o inicio do quadro)
    la   t1, quadro_inicio
    sw   t0, 0(t1)

    li   a0, SC_ESC                    # ESC sai
    call tecla_pressionada
    beqz a0, lj_estado
    li   a7, 10
    ecall

lj_estado:
    la   t0, estado_jogo
    lw   t0, 0(t0)
    bnez t0, lj_pergunta
    call estado_jogando
    j    lj_espera
lj_pergunta:
    call estado_pergunta

lj_espera:                             # espera o resto do quadro (16 ms)
    csrr t0, time
    la   t1, quadro_inicio
    lw   t1, 0(t1)
    sub  t0, t0, t1
    li   t1, MS_POR_QUADRO
    blt  t0, t1, lj_espera
    j    loop_jogo


# --------------------------------------------------------------------------
# iniciar_jogo: coloca tudo no comeco (tambem usado quando as vidas acabam)
# --------------------------------------------------------------------------
iniciar_jogo:
    addi sp, sp, -4
    sw   ra, 0(sp)
    li   t1, 16
    la   t0, jogador_x
    sw   t1, 0(t0)
    li   t1, 188                       # 208 (chao) - 20 (altura)
    la   t0, jogador_y
    sw   t1, 0(t0)
    la   t0, jogador_vy
    sw   zero, 0(t0)
    la   t0, jogador_invuln
    sw   zero, 0(t0)
    li   t1, VIDAS_INICIAIS
    la   t0, jogador_vidas
    sw   t1, 0(t0)
    li   t1, CHEFE_VIDAS
    la   t0, chefe_vidas
    sw   t1, 0(t0)
    la   t0, perguntas_usadas
    sw   zero, 0(t0)
    la   t0, estado_jogo
    li   t1, ESTADO_JOGANDO
    sw   t1, 0(t0)
    la   a0, lista_fase
    call iniciar_monstros
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# --------------------------------------------------------------------------
# estado_jogando: o que acontece em cada quadro enquanto se joga
# --------------------------------------------------------------------------
estado_jogando:
    addi sp, sp, -4
    sw   ra, 0(sp)
    call atualizar_estudante
    call atualizar_monstros
    call colidir_monstros
    call colidir_chefe
    li   a0, SC_P                      # P = abre a pergunta (atalho de teste)
    call tecla_pressionada
    beqz a0, ej_confere
    la   a0, perguntas_aoc
    call iniciar_pergunta
ej_confere:
    la   t0, estado_jogo               # se abriu a pergunta, ela ja se desenhou
    lw   t0, 0(t0)
    li   t1, ESTADO_PERGUNTA
    beq  t0, t1, ej_fim
    call frame_escondido               # desenha na tela escondida...
    call desenhar_cena
    call mostrar_frame                 # ...e troca (a tela nao pisca)
ej_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


############################################################################
#                        PARTE 1 - MONSTROS
############################################################################

# --------------------------------------------------------------------------
# iniciar_monstros: copia a lista da fase para o vetor 'monstros'
#   a0 = endereco da lista (lista_fase)
#   Cada monstro da lista tem 4 words (tipo, comportamento, coluna, linha).
#   No vetor cada monstro ocupa 48 bytes. Coluna/linha viram pixel (x 16).
# --------------------------------------------------------------------------
iniciar_monstros:
    lw   t1, 0(a0)                     # t1 = quantos monstros a fase tem
    li   t2, MAX_MONSTROS
    ble  t1, t2, im_ok                 # nao passa do maximo
    mv   t1, t2
im_ok:
    la   t3, monstros_total
    sw   t1, 0(t3)
    addi t0, a0, 4                     # t0 = primeiro monstro da lista (le 4 words)
    la   t3, monstros                  # t3 = onde gravar no vetor
    li   t4, 0                         # t4 = contador
im_loop:
    bge  t4, t1, im_fim
    lw   t5, 0(t0)
    sw   t5, 16(t3)                    # tipo
    lw   t5, 4(t0)
    sw   t5, 20(t3)                    # comportamento
    lw   t5, 8(t0)
    slli t5, t5, 4                     # coluna * 16 = pixel
    sw   t5, 0(t3)                     # x
    lw   t5, 12(t0)
    slli t5, t5, 4                     # linha * 16 = pixel
    sw   t5, 4(t3)                     # y
    sw   t5, 36(t3)                    # y base (os voadores oscilam em volta dele)
    li   t5, -1
    sw   t5, 8(t3)                     # direcao: nasce indo para a esquerda
    li   t5, 1
    sw   t5, 12(t3)                    # vivo
    sw   zero, 24(t3)                  # vy = 0
    slli t5, t4, 3                     # contador = indice * 8 (cada um comeca diferente)
    sw   t5, 32(t3)
    addi t0, t0, 16                    # proximo da lista (4 words = 16 bytes)
    addi t3, t3, TAM_MONSTRO           # proximo do vetor (+48 bytes)
    addi t4, t4, 1
    j    im_loop
im_fim:
    ret


# --------------------------------------------------------------------------
# atualizar_monstros: percorre o vetor; cada monstro vivo faz o comportamento dele
# --------------------------------------------------------------------------
atualizar_monstros:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    la   t0, monstros_total
    lw   s2, 0(t0)                     # s2 = quantos monstros
    la   s1, monstros                  # s1 = monstro atual (comeca no primeiro)
    li   s3, 0                         # s3 = contador
am_loop:
    bge  s3, s2, am_fim
    lw   t0, 12(s1)                    # vivo?
    beqz t0, am_prox
    mv   a0, s1                        # a0 = o monstro (argumento das rotinas)
    lw   t0, 20(s1)                    # comportamento
    li   t1, COMP_PULA
    beq  t0, t1, am_pula
    li   t1, COMP_VOA
    beq  t0, t1, am_voa
    li   t1, COMP_PERSEGUE
    beq  t0, t1, am_persegue
    call monstro_andar                 # (COMP_ANDA = 0)
    j    am_prox
am_pula:
    call monstro_pular
    j    am_prox
am_voa:
    call monstro_voar
    j    am_prox
am_persegue:
    call monstro_persegue
am_prox:
    addi s1, s1, TAM_MONSTRO           # percorrer o vetor = somar 48 ao ponteiro
    addi s3, s3, 1
    j    am_loop
am_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# --------------------------------------------------------------------------
# frente_livre: o monstro pode andar 1 pixel para a frente?
#   a0 = monstro    a1 = 1 para exigir chao a frente (quem anda no chao)
#   devolve a0 = 1 se pode; se nao pode, o monstro JA VIRA para o outro lado
# --------------------------------------------------------------------------
frente_livre:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    mv   s1, a0                        # s1 = monstro
    mv   s3, a1                        # s3 = exige chao?
    lw   t0, 8(s1)                     # direcao
    lw   s2, 0(s1)
    add  s2, s2, t0                    # s2 = x depois do passo...
    blez t0, fl_testa
    addi s2, s2, 15                    # ...e se vai para a direita, usa a borda direita
fl_testa:
    mv   a0, s2
    lw   a1, 4(s1)
    addi a1, a1, 1
    call ponto_solido
    bnez a0, fl_vira                   # parede (parte de cima do corpo)
    mv   a0, s2
    lw   a1, 4(s1)
    addi a1, a1, 14
    call ponto_solido
    bnez a0, fl_vira                   # parede (parte de baixo do corpo)
    beqz s3, fl_sim                    # nao precisa de chao (voador)
    mv   a0, s2
    lw   a1, 4(s1)
    addi a1, a1, 16                    # logo abaixo dos pes
    call ponto_solido
    beqz a0, fl_vira                   # nao tem chao: e uma beirada, vira
fl_sim:
    li   a0, 1
    j    fl_fim
fl_vira:
    lw   t0, 8(s1)
    sub  t0, zero, t0                  # direcao = -direcao
    sw   t0, 8(s1)
    li   a0, 0
fl_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# --------------------------------------------------------------------------
# andar_1_pixel: se frente_livre deixar, x = x + direcao
#   a0 = monstro    a1 = exige chao (1) ou nao (0)
# --------------------------------------------------------------------------
andar_1_pixel:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    call frente_livre
    beqz a0, a1p_fim                   # nao pode: ja virou
    lw   t0, 0(s1)
    lw   t1, 8(s1)
    add  t0, t0, t1                    # x = x + direcao
    sw   t0, 0(s1)
a1p_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# monstro_andar (COMP_ANDA): patrulha o chao, vira na parede ou na beirada
# --------------------------------------------------------------------------
monstro_andar:
    addi sp, sp, -4
    sw   ra, 0(sp)
    li   a1, 1                         # precisa de chao a frente
    call andar_1_pixel
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# --------------------------------------------------------------------------
# monstro_voar (COMP_VOA): y = y_base + tabela_onda[(contador / 4) mod 32]
#   anda na horizontal (vira so na parede) e sobe/desce seguindo a onda
# --------------------------------------------------------------------------
monstro_voar:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    lw   t0, 32(s1)                    # contador
    addi t0, t0, 1
    sw   t0, 32(s1)
    srli t0, t0, 2                     # contador / 4 (a onda muda a cada 4 quadros)
    andi t0, t0, 31                    # mod 32 (a tabela tem 32 valores)
    la   t1, tabela_onda
    add  t1, t1, t0                    # endereco do valor (1 byte cada)
    lb   t1, 0(t1)                     # lb: byte COM SINAL (-10 a 10)
    lw   t2, 36(s1)                    # y base
    add  t2, t2, t1
    sw   t2, 4(s1)                     # y = y base + onda
    mv   a0, s1
    li   a1, 0                         # voador nao precisa de chao
    call andar_1_pixel
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# monstro_no_chao: a0 = monstro  ->  a0 = 1 se tem chao logo abaixo dos pes
# --------------------------------------------------------------------------
monstro_no_chao:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    lw   a0, 0(s1)
    addi a0, a0, 3                     # pe esquerdo
    lw   a1, 4(s1)
    addi a1, a1, 16
    call ponto_solido
    bnez a0, mnc_fim
    lw   a0, 0(s1)
    addi a0, a0, 12                    # pe direito
    lw   a1, 4(s1)
    addi a1, a1, 16
    call ponto_solido
mnc_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# monstro_pular (COMP_PULA): no chao espera 60 quadros e pula; tem gravidade propria
#   vy (+24) = velocidade vertical: negativo sobe, positivo desce
# --------------------------------------------------------------------------
monstro_pular:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    mv   s1, a0

    # ---- vertical ----
    mv   a0, s1
    call monstro_no_chao
    mv   s2, a0                        # s2 = esta no chao?
    lw   t0, 24(s1)                    # vy
    beqz s2, mp_ar
    bltz t0, mp_ar                     # acabou de pular: ainda subindo
    sw   zero, 24(s1)                  # no chao: parado, conta o tempo do proximo pulo
    lw   t1, 32(s1)
    addi t1, t1, 1
    sw   t1, 32(s1)
    li   t2, MONSTRO_PULO_INTERVALO
    blt  t1, t2, mp_ar
    sw   zero, 32(s1)                  # contador volta a 0
    li   t0, MONSTRO_PULO_FORCA        # PULA: vy fica negativa
    sub  t0, zero, t0
    sw   t0, 24(s1)
    li   s2, 0                         # agora esta no ar
mp_ar:
    lw   t0, 24(s1)
    addi t0, t0, MONSTRO_GRAVIDADE     # gravidade: vy aumenta 1 por quadro
    li   t1, VEL_QUEDA_MAX
    ble  t0, t1, mp_vy_ok
    mv   t0, t1
mp_vy_ok:
    sw   t0, 24(s1)
    mv   s3, t0                        # s3 = quantos pixels mover (com sinal)
mp_y_loop:                             # move 1 pixel de cada vez
    beqz s3, mp_horizontal
    bltz s3, mp_sobe
    mv   a0, s1                        # descendo: para se tiver chao
    call monstro_no_chao
    bnez a0, mp_parou
    lw   t0, 4(s1)
    addi t0, t0, 1
    sw   t0, 4(s1)
    addi s3, s3, -1
    j    mp_y_loop
mp_sobe:
    lw   a0, 0(s1)
    addi a0, a0, 8
    lw   a1, 4(s1)
    addi a1, a1, -1                    # logo acima da cabeca
    call ponto_solido
    bnez a0, mp_parou                  # bateu a cabeca
    lw   t0, 4(s1)
    addi t0, t0, -1
    sw   t0, 4(s1)
    addi s3, s3, 1
    j    mp_y_loop
mp_parou:
    sw   zero, 24(s1)

    # ---- horizontal ----
mp_horizontal:
    mv   a0, s1
    mv   a1, s2                        # no chao exige chao a frente; no ar nao
    call andar_1_pixel
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# --------------------------------------------------------------------------
# monstro_persegue (COMP_PERSEGUE) - DESAFIO: anda na direcao do estudante
#   quando ele esta a menos de PERSEGUE_DIST (100) pixels; senao fica parado.
# --------------------------------------------------------------------------
monstro_persegue:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    la   t0, jogador_x
    lw   t0, 0(t0)
    lw   t1, 0(s1)
    sub  t2, t0, t1                    # t2 = x do estudante - x do monstro
    li   t3, 1                         # direcao = direita...
    bgez t2, mpe_dist
    li   t3, -1                        # ...ou esquerda, se o estudante esta a esquerda
    sub  t2, zero, t2                  # t2 = valor absoluto da distancia
mpe_dist:
    li   t4, PERSEGUE_DIST
    bge  t2, t4, mpe_fim               # longe demais: nao faz nada
    sw   t3, 8(s1)                     # vira para o estudante
    mv   a0, s1
    li   a1, 1                         # anda no chao (nao cai da beirada)
    call andar_1_pixel
mpe_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# colidir_monstros: o estudante encostou em algum monstro?
#   Caindo e com os pes na metade de cima do monstro = PISAO (monstro morre).
#   Qualquer outro contato = DANO.
# --------------------------------------------------------------------------
colidir_monstros:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    la   t0, monstros_total
    lw   s2, 0(t0)
    la   s1, monstros
    li   s3, 0
cm_loop:
    bge  s3, s2, cm_fim
    lw   t0, 12(s1)
    beqz t0, cm_prox                   # morto: ignora
    lw   a0, 0(s1)                     # caixa do monstro: x, y, x+15, y+15
    lw   a1, 4(s1)
    addi a2, a0, 15
    addi a3, a1, 15
    call encosta_no_jogador
    beqz a0, cm_prox                   # nao encostou

    # encostou! e pisao? (caindo E pes na metade de cima do monstro)
    la   t0, jogador_vy
    lw   t1, 0(t0)
    blez t1, cm_dano                   # nao esta caindo: dano
    la   t2, jogador_y
    lw   t2, 0(t2)
    addi t2, t2, 19                    # t2 = y dos pes (y + altura - 1)
    lw   t3, 4(s1)
    addi t3, t3, 8                     # t3 = meio do monstro
    blt  t3, t2, cm_dano               # pes abaixo do meio: dano
    sw   zero, 12(s1)                  # PISAO: o monstro morre
    li   t1, QUIQUE_PISAO
    sub  t1, zero, t1
    sw   t1, 0(t0)                     # o estudante quica (vy negativa)
    lw   t0, 16(s1)                    # tipo
    slli t0, t0, 2                     # tipo * 4 = posicao na tabela de words
    la   t1, sons_monstros
    add  t1, t1, t0
    lw   a0, 0(t1)
    call tocar_nota                    # barulho do tipo
    j    cm_prox

cm_dano:
    la   t0, jogador_invuln
    lw   t0, 0(t0)
    bgtz t0, cm_prox                   # acabou de levar dano: invencivel
    call dano_jogador
    j    cm_fim                        # so 1 dano por quadro
cm_prox:
    addi s1, s1, TAM_MONSTRO
    addi s3, s3, 1
    j    cm_loop
cm_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# --------------------------------------------------------------------------
# desenhar_monstros: a0 = frame de destino. Cada monstro e um quadrado 16 x 16
#   com a cor do tipo (tabela cores_monstros) e um "olho" branco que mostra
#   para que lado ele olha.
# --------------------------------------------------------------------------
desenhar_monstros:
    addi sp, sp, -20
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    mv   s4, a0                        # s4 = frame
    la   t0, monstros_total
    lw   s2, 0(t0)
    la   s1, monstros
    li   s3, 0
dm_loop:
    bge  s3, s2, dm_fim
    lw   t0, 12(s1)
    beqz t0, dm_prox                   # morto: nao desenha
    lw   t4, 16(s1)                    # tipo
    slli t4, t4, 2                     # tipo * 4
    la   t5, cores_monstros
    add  t5, t5, t4
    lw   a4, 0(t5)                     # a4 = cor do tipo
    lw   a0, 0(s1)
    lw   a1, 4(s1)
    li   a2, 16
    li   a3, 16
    mv   a5, s4
    call preencher_retangulo           # o corpo
    lw   t0, 8(s1)                     # olho: do lado para onde ele anda
    lw   a0, 0(s1)
    bgtz t0, dm_olho_dir
    addi a0, a0, 2
    j    dm_olho
dm_olho_dir:
    addi a0, a0, 10
dm_olho:
    lw   a1, 4(s1)
    addi a1, a1, 4
    li   a2, 4
    li   a3, 4
    li   a4, COR_BRANCO
    mv   a5, s4
    call preencher_retangulo
dm_prox:
    addi s1, s1, TAM_MONSTRO
    addi s3, s3, 1
    j    dm_loop
dm_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    addi sp, sp, 20
    ret


############################################################################
#                  PARTE 2 - PERGUNTAS DO CHEFAO
############################################################################

# --------------------------------------------------------------------------
# iniciar_pergunta: sorteia uma pergunta SEM REPETIR e abre a tela de pergunta
#   a0 = tabela de perguntas (primeira word = quantidade)
#   perguntas_usadas e uma mascara: o bit N vale 1 se a pergunta N ja saiu.
# --------------------------------------------------------------------------
iniciar_pergunta:
    addi sp, sp, -12
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    mv   s1, a0                        # s1 = tabela
    lw   s2, 0(s1)                     # s2 = quantas perguntas existem
    la   t0, perguntas_usadas
    lw   t1, 0(t0)                     # t1 = mascara das ja usadas
    li   t2, 1
    sll  t2, t2, s2                    # 1 << quantidade
    addi t2, t2, -1                    # t2 = mascara com TODAS (ex.: 6 -> 0b111111)
    and  t3, t1, t2
    bne  t3, t2, ip_sorteia            # ainda sobrou alguma
    sw   zero, 0(t0)                   # todas ja sairam: zera a mascara e recomeca
ip_sorteia:
    call misturar_semente
    call aleatorio
    remu t0, a0, s2                    # t0 = numero sorteado (0 ate quantidade-1)
    la   t1, perguntas_usadas
    lw   t1, 0(t1)
ip_procura:                            # se ja saiu, pega a proxima livre
    srl  t2, t1, t0                    # leva o bit t0 para a posicao 0
    andi t2, t2, 1                     # t2 = bit da pergunta t0
    beqz t2, ip_achou                  # 0 = ainda nao saiu: achamos
    addi t0, t0, 1                     # senao tenta a proxima
    blt  t0, s2, ip_procura
    li   t0, 0                         # passou da ultima: volta para a 0
    j    ip_procura
ip_achou:
    li   t2, 1
    sll  t2, t2, t0                    # 1 << numero
    or   t1, t1, t2                    # liga o bit: "esta ja saiu"
    la   t3, perguntas_usadas
    sw   t1, 0(t3)
    li   t2, TAM_PERGUNTA
    mul  t0, t0, t2                    # numero * 24 bytes
    add  t0, t0, s1
    addi t0, t0, 4                     # pula a word da quantidade
    la   t1, pergunta_atual
    sw   t0, 0(t1)                     # guarda o endereco da pergunta sorteada
    la   t0, pergunta_fase
    sw   zero, 0(t0)                   # 0 = esperando a resposta
    la   t0, pergunta_timer
    sw   zero, 0(t0)
    la   t0, estado_jogo
    li   t1, ESTADO_PERGUNTA
    sw   t1, 0(t0)
    call desenhar_tela_pergunta
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    addi sp, sp, 12
    ret


# --------------------------------------------------------------------------
# estado_pergunta: chamada a cada quadro enquanto a tela de pergunta esta aberta
#   fase 0 = espera uma tecla (1 a 4)    fase 1 = mostra certo/errado
# --------------------------------------------------------------------------
estado_pergunta:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    la   t0, pergunta_timer            # timer = quadros desde que a tela abriu
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    la   t0, pergunta_fase
    lw   t0, 0(t0)
    bnez t0, ep_resultado

    # ---- esperando: qual tecla (1 a 4) foi apertada? ----
    li   t2, 20                        # nos primeiros 20 quadros ignora o teclado
    blt  t1, t2, ep_fim                # (quem vinha segurando uma tecla nao responde sem querer)
    li   s1, 0                         # s1 = alternativa que estamos testando (0 a 3)
ep_tecla:
    la   t0, teclas_alt                # tabela com o scancode das teclas 1, 2, 3, 4
    slli t1, s1, 2                     # s1 * 4 (cada item e 1 word)
    add  t0, t0, t1
    lw   a0, 0(t0)
    call tecla_pressionada
    bnez a0, ep_respondeu              # apertou a tecla da alternativa s1
    addi s1, s1, 1
    li   t0, 4
    blt  s1, t0, ep_tecla
    j    ep_fim                        # nenhuma tecla: espera o proximo quadro
ep_respondeu:
    la   t0, pergunta_escolha
    sw   s1, 0(t0)                     # guarda a escolha (0 a 3)
    la   t0, pergunta_fase
    li   t1, 1
    sw   t1, 0(t0)                     # agora mostra o resultado
    la   t0, pergunta_timer
    sw   zero, 0(t0)
    call resposta_certa
    li   t0, 84                        # nota aguda = acertou
    bnez a0, ep_som
    li   t0, 36                        # nota grave = errou
ep_som:
    mv   a0, t0
    call tocar_nota
    call desenhar_tela_pergunta        # redesenha com verde/vermelho
    j    ep_fim

    # ---- mostrando o resultado ----
ep_resultado:
    li   t2, PERGUNTA_RESULTADO
    bge  t1, t2, ep_fecha              # acabou o tempo
    li   t2, 30                        # depois de meio segundo, ENTER pula a espera
    blt  t1, t2, ep_fim
    li   a0, SC_ENTER
    call tecla_pressionada
    beqz a0, ep_fim
ep_fecha:
    la   t0, estado_jogo               # volta para o jogo...
    li   t1, ESTADO_JOGANDO
    sw   t1, 0(t0)
    call resposta_certa                # ...e aplica o resultado
    beqz a0, ep_erro
    la   t0, chefe_vidas               # acertou: o chefao perde 1 vida
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    j    ep_afasta
ep_erro:
    call dano_jogador                  # errou: o estudante perde 1 coracao
ep_afasta:
    li   t1, 200                       # afasta o estudante do chefao
    la   t0, jogador_x
    sw   t1, 0(t0)
    li   t1, 188
    la   t0, jogador_y
    sw   t1, 0(t0)
    la   t0, jogador_vy
    sw   zero, 0(t0)
    li   t1, INVULN_QUADROS            # e fica invencivel por um tempo ao voltar
    la   t0, jogador_invuln
    sw   t1, 0(t0)
ep_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# resposta_certa: a0 = 1 se a alternativa escolhida e a certa, senao 0
# --------------------------------------------------------------------------
resposta_certa:
    la   t0, pergunta_atual
    lw   t0, 0(t0)                     # endereco da pergunta
    lw   t1, 20(t0)                    # +20 = campo "certa" (0 a 3)
    la   t2, pergunta_escolha
    lw   t2, 0(t2)
    sub  a0, t1, t2                    # 0 se forem iguais
    seqz a0, a0                        # 1 se a diferenca for 0
    ret


# --------------------------------------------------------------------------
# desenhar_tela_pergunta: desenha o jogo congelado + o painel da pergunta.
#   Roda so 2 vezes por pergunta (ao abrir e ao responder).
#   O texto e escrito pela rotina 'escrever' (mais abaixo).
# --------------------------------------------------------------------------
desenhar_tela_pergunta:
    addi sp, sp, -24
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s5, 20(sp)
    call frame_escondido
    mv   s1, a0                        # s1 = frame onde vamos desenhar
    call desenhar_cena                 # o jogo congelado por tras
    li   a0, 10                        # painel azul
    li   a1, 30
    li   a2, 300
    li   a3, 170
    li   a4, COR_PAINEL
    mv   a5, s1
    call preencher_retangulo
    la   a0, txt_titulo
    li   a1, 20
    li   a2, 38
    li   a3, TXT_AMARELO
    mv   a4, s1
    call escrever
    la   t0, pergunta_atual
    lw   s2, 0(t0)                     # s2 = a pergunta
    lw   a0, 0(s2)                     # +0 = enunciado
    li   a1, 20
    li   a2, 58
    li   a3, TXT_BRANCO
    mv   a4, s1
    call escrever

    li   s3, 0                         # s3 = alternativa (0 a 3)
dtp_alt:
    li   t0, 20
    mul  s4, s3, t0
    addi s4, s4, 90                    # s4 = y desta alternativa (90, 110, 130, 150)
    li   s5, COR_PAINEL                # s5 = cor de fundo da linha
    la   t0, pergunta_fase
    lw   t0, 0(t0)
    beqz t0, dtp_texto                 # ainda sem resposta: sem destaque
    lw   t1, 20(s2)                    # campo "certa"
    li   s5, COR_VERDE_ESCURO          # a certa fica verde
    beq  s3, t1, dtp_destaque
    li   s5, COR_PAINEL
    la   t0, pergunta_escolha
    lw   t0, 0(t0)
    bne  s3, t0, dtp_texto
    li   s5, COR_VERMELHO_ESCURO       # a errada que o jogador escolheu fica vermelha
dtp_destaque:
    li   a0, 14
    addi a1, s4, -3
    li   a2, 292
    li   a3, 16
    mv   a4, s5
    mv   a5, s1
    call preencher_retangulo
dtp_texto:
    la   t0, rotulos_alt               # "1-" "2)" ...
    slli t1, s3, 2
    add  t0, t0, t1
    lw   a0, 0(t0)
    li   a1, 20
    mv   a2, s4
    slli t2, s5, 8                     # fundo vai no byte de cima
    ori  a3, t2, COR_AMARELO
    mv   a4, s1
    call escrever
    slli t1, s3, 2                     # texto da alternativa: +4, +8, +12, +16
    add  t0, s2, t1
    lw   a0, 4(t0)
    li   a1, 44
    mv   a2, s4
    slli t2, s5, 8
    ori  a3, t2, COR_BRANCO
    mv   a4, s1
    call escrever
    addi s3, s3, 1
    li   t0, 4
    blt  s3, t0, dtp_alt

    la   t0, pergunta_fase             # rodape: instrucao ou resultado
    lw   t0, 0(t0)
    la   a0, txt_ajuda
    li   a3, TXT_CINZA
    beqz t0, dtp_rodape
    call resposta_certa
    mv   t1, a0
    la   a0, txt_certo
    li   a3, TXT_VERDE
    bnez t1, dtp_rodape
    la   a0, txt_errado
    li   a3, TXT_VERMELHO
dtp_rodape:
    li   a1, 20
    li   a2, 178
    mv   a4, s1
    call escrever
    call mostrar_frame                 # mostra a tela que acabamos de desenhar
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s5, 20(sp)
    addi sp, sp, 24
    ret

# escrever: desenha um texto com a fonte da tabela 'fonte' (sem ecall).
#   a0 = texto, a1 = x, a2 = y, a3 = cor da letra + (cor do fundo << 8), a4 = frame
#   Cada letra e uma grade de 7 colunas x 8 linhas; cada linha da letra e 1 byte
#   (bit 1 = pixel da letra, bit 0 = fundo). Minusculas viram maiusculas.
escrever:
    li   t0, LARGURA_TELA
    mul  t1, a2, t0
    add  t1, t1, a1
    add  t1, t1, a4                    # t1 = endereco do canto de cima-esquerda da letra
    andi t5, a3, 255                   # t5 = cor da letra
    srli t6, a3, 8
    andi t6, t6, 255                   # t6 = cor do fundo
es_letra:
    lbu  t0, 0(a0)                     # proxima letra do texto
    beqz t0, es_fim                    # 0 = fim do texto
    li   t2, 97
    blt  t0, t2, es_indice
    li   t2, 123
    bge  t0, t2, es_indice
    addi t0, t0, -32                   # a..z -> A..Z
es_indice:
    addi t0, t0, -32                   # a fonte comeca no espaco (codigo 32)
    bltz t0, es_branco
    li   t2, 64
    blt  t0, t2, es_acha
es_branco:
    li   t0, 0                         # letra que a fonte nao tem: espaco
es_acha:
    slli t0, t0, 3                     # indice * 8 bytes
    la   t2, fonte
    add  t2, t2, t0                    # t2 = as 8 linhas desta letra
    mv   t4, t1                        # t4 = pixel do comeco da linha
    li   t3, 0                         # t3 = linha (0 a 7)
es_linha:
    lbu  a5, 0(t2)                     # a5 = bits da linha
    mv   a6, t4                        # a6 = pixel atual
    li   a7, 128                       # mascara: comeca no bit da esquerda
es_pixel:
    and  t0, a5, a7
    beqz t0, es_fundo
    sb   t5, 0(a6)                     # bit 1: cor da letra
    j    es_prox_pixel
es_fundo:
    sb   t6, 0(a6)                     # bit 0: cor do fundo
es_prox_pixel:
    addi a6, a6, 1
    srli a7, a7, 1
    li   t0, 1
    bgt  a7, t0, es_pixel              # 7 colunas
    addi t2, t2, 1                     # proxima linha da letra
    addi t4, t4, LARGURA_TELA          # uma linha de pixels para baixo
    addi t3, t3, 1
    li   t0, 8
    blt  t3, t0, es_linha
    addi t1, t1, 7                     # proxima letra: 7 pixels para a direita
    addi a0, a0, 1
    j    es_letra
es_fim:
    ret


############################################################################
#          PARTE 3 - APOIO
############################################################################

# --------------------------------------------------------------------------
# ponto_solido: a0 = x, a1 = y  ->  a0 = 1 se o pixel e parede, chao ou plataforma
#   Paredes = as bordas da tela.
# --------------------------------------------------------------------------
ponto_solido:
    bltz a0, ps_sim                    # parede da esquerda
    li   t0, LARGURA_TELA
    bge  a0, t0, ps_sim                # parede da direita
    li   t0, CHAO_Y
    bge  a1, t0, ps_sim                # chao
    li   t0, PLAT_X0                   # dentro da plataforma?
    blt  a0, t0, ps_nao
    li   t0, PLAT_X1
    bge  a0, t0, ps_nao
    li   t0, PLAT_Y0
    blt  a1, t0, ps_nao
    li   t0, PLAT_Y1
    bge  a1, t0, ps_nao
ps_sim:
    li   a0, 1
    ret
ps_nao:
    li   a0, 0
    ret


# --------------------------------------------------------------------------
# encosta_no_jogador: a0,a1 = x,y de cima-esquerda da caixa;
#                     a2,a3 = x,y de baixo-direita   ->  a0 = 1 se bate no estudante
# --------------------------------------------------------------------------
encosta_no_jogador:
    la   t0, jogador_x
    lw   t1, 0(t0)                     # t1 = esquerda do estudante
    la   t0, jogador_y
    lw   t2, 0(t0)                     # t2 = topo
    addi t3, t1, EST_W
    addi t3, t3, -1                    # t3 = direita
    addi t4, t2, EST_H
    addi t4, t4, -1                    # t4 = base
    blt  a2, t1, en_nao                # caixa toda a esquerda
    bgt  a0, t3, en_nao                # caixa toda a direita
    blt  a3, t2, en_nao                # caixa toda acima
    bgt  a1, t4, en_nao                # caixa toda abaixo
    li   a0, 1
    ret
en_nao:
    li   a0, 0
    ret


# --------------------------------------------------------------------------
# dano_jogador: perde 1 vida; fica invencivel por um tempo; sem vidas = recomeca
# --------------------------------------------------------------------------
dano_jogador:
    addi sp, sp, -4
    sw   ra, 0(sp)
    la   t0, jogador_vidas
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    li   t1, INVULN_QUADROS
    la   t0, jogador_invuln
    sw   t1, 0(t0)
    li   t1, -6                        # pulinho do dano
    la   t0, jogador_vy
    sw   t1, 0(t0)
    li   a0, 40
    call tocar_nota
    la   t0, jogador_vidas
    lw   t1, 0(t0)
    bgtz t1, dj_fim
    call iniciar_jogo                  # acabaram as vidas: comeca de novo
dj_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# --------------------------------------------------------------------------
# colidir_chefe: encostar no chefao abre a pergunta (se ele ainda tem vida)
# --------------------------------------------------------------------------
colidir_chefe:
    addi sp, sp, -4
    sw   ra, 0(sp)
    la   t0, chefe_vidas
    lw   t0, 0(t0)
    blez t0, cc_fim                    # chefao ja derrotado
    li   a0, CHEFE_X
    li   a1, CHEFE_Y
    li   a2, CHEFE_X1
    li   a3, CHEFE_Y1
    call encosta_no_jogador
    beqz a0, cc_fim
    la   a0, perguntas_aoc
    call iniciar_pergunta
cc_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# --------------------------------------------------------------------------
# atualizar_estudante: A/D andam, W/ESPACO pulam, com gravidade.
#   Anda e cai 1 pixel de cada vez, testando se bateu em algo (ponto_solido).
# --------------------------------------------------------------------------
atualizar_estudante:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)

    # ---- horizontal: s1 = direcao (-1, 0 ou 1) ----
    li   s1, 0
    li   a0, SC_A
    call tecla_pressionada
    beqz a0, ae_tecla_d
    addi s1, s1, -1
ae_tecla_d:
    li   a0, SC_D
    call tecla_pressionada
    beqz a0, ae_anda
    addi s1, s1, 1
ae_anda:
    li   s2, VEL_ANDAR                 # s2 = pixels que ainda pode andar neste quadro
ae_passo:
    beqz s1, ae_vertical
    beqz s2, ae_vertical
    la   t0, jogador_x
    lw   s3, 0(t0)
    add  s3, s3, s1                    # s3 = x depois deste passo
    mv   a0, s3
    bltz s1, ae_borda
    addi a0, a0, EST_W
    addi a0, a0, -1                    # indo para a direita: usa a borda direita
ae_borda:
    call estudante_bate_lado
    bnez a0, ae_vertical               # bateu: para
    la   t0, jogador_x
    sw   s3, 0(t0)
    addi s2, s2, -1
    j    ae_passo

    # ---- vertical ----
ae_vertical:
    la   t0, jogador_vy
    lw   s1, 0(t0)
    addi s1, s1, GRAVIDADE
    li   t1, VEL_QUEDA_MAX
    ble  s1, t1, ae_vy_ok
    mv   s1, t1
ae_vy_ok:
    mv   s2, s1                        # s2 = pixels a mover (com sinal)
ae_v_loop:
    beqz s2, ae_v_fim
    bltz s2, ae_sobe
    call estudante_no_chao             # descendo: para se tiver chao
    bnez a0, ae_v_para
    la   t0, jogador_y
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    addi s2, s2, -1
    j    ae_v_loop
ae_sobe:
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, 6
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, -1                    # logo acima da cabeca
    call ponto_solido
    bnez a0, ae_v_para                 # bateu a cabeca
    la   t0, jogador_y
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    addi s2, s2, 1
    j    ae_v_loop
ae_v_para:
    li   s1, 0
ae_v_fim:
    la   t0, jogador_vy
    sw   s1, 0(t0)
    call estudante_no_chao             # no chao e apertou pulo?
    beqz a0, ae_invuln
    li   a0, SC_W
    call tecla_pressionada
    bnez a0, ae_pula
    li   a0, SC_ESPACO
    call tecla_pressionada
    beqz a0, ae_invuln
ae_pula:
    li   t1, FORCA_PULO
    sub  t1, zero, t1
    la   t0, jogador_vy
    sw   t1, 0(t0)
ae_invuln:
    la   t0, jogador_invuln            # conta o tempo de invencibilidade
    lw   t1, 0(t0)
    blez t1, ae_fim
    addi t1, t1, -1
    sw   t1, 0(t0)
ae_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret

# estudante_no_chao: a0 = 1 se ha chao logo abaixo dos pes
estudante_no_chao:
    addi sp, sp, -4
    sw   ra, 0(sp)
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, 1
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, EST_H
    call ponto_solido
    bnez a0, enc_fim
    la   t0, jogador_x
    lw   a0, 0(t0)
    addi a0, a0, EST_W
    addi a0, a0, -2
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, EST_H
    call ponto_solido
enc_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

# estudante_bate_lado: a0 = x da borda  ->  a0 = 1 se ha algo solido ali (cima ou baixo do corpo)
estudante_bate_lado:
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    mv   s1, a0
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, 2
    call ponto_solido
    bnez a0, ebl_fim
    mv   a0, s1
    la   t0, jogador_y
    lw   a1, 0(t0)
    addi a1, a1, EST_H
    addi a1, a1, -2
    call ponto_solido
ebl_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
    ret


# --------------------------------------------------------------------------
# desenhar_cena: a0 = frame. Ceu, chao, plataforma, chefao, monstros, estudante, coracoes
# --------------------------------------------------------------------------
desenhar_cena:
    addi sp, sp, -16
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    mv   s1, a0                        # s1 = frame
    li   a1, COR_CEU
    call preencher_frame

    li   a0, 0                         # chao
    li   a1, CHAO_Y
    li   a2, 320
    li   a3, 32
    li   a4, COR_CHAO
    mv   a5, s1
    call preencher_retangulo
    li   a0, PLAT_X0                   # plataforma
    li   a1, PLAT_Y0
    li   a2, 80
    li   a3, 8
    li   a4, COR_PLATAFORMA
    mv   a5, s1
    call preencher_retangulo

    la   t0, chefe_vidas               # chefao (ou bandeira verde se foi derrotado)
    lw   s2, 0(t0)
    bgtz s2, dc_chefe
    li   a0, 292                       # bandeira: mastro + pano
    li   a1, 176
    li   a2, 4
    li   a3, 32
    li   a4, COR_BRANCO
    mv   a5, s1
    call preencher_retangulo
    li   a0, 296
    li   a1, 176
    li   a2, 12
    li   a3, 8
    li   a4, COR_VERDE
    mv   a5, s1
    call preencher_retangulo
    j    dc_monstros
dc_chefe:
    li   a0, CHEFE_X
    li   a1, CHEFE_Y
    li   a2, 24
    li   a3, 32
    li   a4, COR_CHEFE
    mv   a5, s1
    call preencher_retangulo
    li   a0, 284                       # olhos
    li   a1, 184
    li   a2, 6
    li   a3, 6
    li   a4, COR_BRANCO
    mv   a5, s1
    call preencher_retangulo
    li   a0, 294
    li   a1, 184
    li   a2, 6
    li   a3, 6
    li   a4, COR_BRANCO
    mv   a5, s1
    call preencher_retangulo
    li   s3, 0                         # 1 quadradinho amarelo por vida do chefao
dc_vidas_chefe:
    bge  s3, s2, dc_monstros
    slli t1, s3, 3
    addi a0, t1, CHEFE_X
    li   a1, 166
    li   a2, 6
    li   a3, 6
    li   a4, COR_AMARELO
    mv   a5, s1
    call preencher_retangulo
    addi s3, s3, 1
    j    dc_vidas_chefe

dc_monstros:
    mv   a0, s1
    call desenhar_monstros

    la   t0, jogador_invuln            # estudante: pisca enquanto esta invencivel
    lw   t0, 0(t0)
    andi t0, t0, 4
    bnez t0, dc_coracoes
    la   t0, jogador_x
    lw   a0, 0(t0)
    la   t0, jogador_y
    lw   a1, 0(t0)
    li   a2, EST_W
    li   a3, EST_H
    li   a4, COR_VERMELHO
    mv   a5, s1
    call preencher_retangulo

dc_coracoes:                           # 1 quadrado vermelho por vida
    la   t0, jogador_vidas
    lw   s2, 0(t0)
    li   s3, 0
dc_vidas:
    bge  s3, s2, dc_fim
    li   t1, 14
    mul  t1, s3, t1
    addi a0, t1, 8
    li   a1, 8
    li   a2, 10
    li   a3, 10
    li   a4, COR_VERMELHO
    mv   a5, s1
    call preencher_retangulo
    addi s3, s3, 1
    j    dc_vidas
dc_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    addi sp, sp, 16
    ret


# --------------------------------------------------------------------------
# preencher_retangulo: a0 = x, a1 = y, a2 = largura, a3 = altura, a4 = cor, a5 = frame
# --------------------------------------------------------------------------
preencher_retangulo:
    li   t0, LARGURA_TELA
    mul  t1, a1, t0                    # y * 320
    add  t1, t1, a0                    # + x
    add  t1, t1, a5                    # + endereco do frame = endereco do 1o pixel
pr_linha:
    blez a3, pr_fim
    mv   t2, t1
    mv   t3, a2
pr_pixel:
    blez t3, pr_prox
    sb   a4, 0(t2)                     # 1 pixel = 1 byte
    addi t2, t2, 1
    addi t3, t3, -1
    j    pr_pixel
pr_prox:
    addi t1, t1, LARGURA_TELA          # proxima linha
    addi a3, a3, -1
    j    pr_linha
pr_fim:
    ret


# preencher_frame: a0 = frame, a1 = cor  (pinta a tela inteira, 4 pixels por vez)
preencher_frame:
    andi a1, a1, 255
    slli t0, a1, 8
    or   a1, a1, t0
    slli t0, a1, 16
    or   a1, a1, t0                    # a1 = a cor repetida 4 vezes
    li   t1, TAMANHO_TELA
    add  t1, a0, t1
pf_loop:
    sw   a1, 0(a0)
    addi a0, a0, 4
    blt  a0, t1, pf_loop
    ret


# frame_escondido: a0 = endereco da tela que NAO esta aparecendo
frame_escondido:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    slli t1, t1, 20                    # 0 ou 0x100000
    li   a0, VIDEO_FRAME0
    add  a0, a0, t1
    ret

# mostrar_frame: troca as telas (a que acabamos de desenhar passa a aparecer)
mostrar_frame:
    la   t0, frame_visivel
    lw   t1, 0(t0)
    xori t1, t1, 1
    sw   t1, 0(t0)
    li   t0, SELETOR_FRAME
    sb   t1, 0(t0)
    ret


# tecla_pressionada: a0 = scancode  ->  a0 = 1 se a tecla esta apertada
#   o mapa tem 1 bit por tecla: byte = scancode / 8, bit = scancode % 8
tecla_pressionada:
    li   t0, MAPA_TECLAS
    srli t1, a0, 3
    add  t0, t0, t1
    lbu  t1, 0(t0)
    andi t2, a0, 7
    srl  t1, t1, t2
    andi a0, t1, 1
    ret


# aleatorio: a0 = numero "aleatorio" de 0 a 32767 (gerador congruente linear)
aleatorio:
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

# misturar_semente: usa o relogio para a sequencia nao ser sempre igual
misturar_semente:
    csrr t1, time
    la   t0, semente
    lw   t2, 0(t0)
    xor  t2, t2, t1
    sw   t2, 0(t0)
    ret


# tocar_nota: a0 = nota MIDI (60 = do central). ecall 31 = som, nao espera acabar.
tocar_nota:
    li   a1, 200                       # duracao em ms
    li   a2, 80                        # instrumento (onda quadrada)
    li   a3, 100                       # volume
    li   a7, 31
    ecall
    ret
