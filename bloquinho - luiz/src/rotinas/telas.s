############################################################################
#  TELAS DO JOGO (um "estado" por tela)  (mesma estrutura do jogo original)
#
#  O laço principal (main.s) chama, a cada quadro, a rotina do estado atual
#  pela tabela_estados (jalr). Cada rotina desenha a sua tela no frame
#  escondido, mostra e vê se é hora de trocar de estado (mudar_estado).
#     estado_menu        0  tela inicial
#     estado_historia    1  explicação (HISTORIA_PAGINAS telas)
#     estado_transicao   2  nome da "fase" antes de começar
#     estado_jogando     3  o jogo em si
#     estado_exemplo     4, 8 e 9: no jogo completo são PERGUNTA, PORTA e CINEMA;
#                        aqui viram uma tela que explica isso
#     estado_morte       5  o jogador pula e cai para fora da tela
#     estado_game_over   6  GAME OVER; ENTER recomeça
#     estado_concluida   7  "concluída"; ENTER volta ao menu
#
#  No jogo completo, várias dessas telas tocavam um som (tocar_som). Isso é da
#  parte de música, então aqui na demo eu tirei.
############################################################################

.eqv HISTORIA_PAGINAS  2               # quantas páginas tem a explicação

.data                                  # área de dados
.align 2                               # alinho em 4 bytes
historia_pagina:  .word 0              # qual página da explicação está aparecendo
paginas_historia: .word txt_historia_1, txt_historia_2   # o texto de cada página

# texto de cada tela de exemplo, pelo número do estado (só 4, 8 e 9 são usados)
textos_exemplo:   .word 0, 0, 0, 0, txt_exemplo_4, 0, 0, 0, txt_exemplo_8, txt_exemplo_9   # 0 = estado sem texto

.text                                  # área de código

# --------------------------------------------------------------------------
# mudar_estado: a0 = novo estado (zera o contador do estado e as teclas novas)
# --------------------------------------------------------------------------
mudar_estado:
    la   t0, estado_jogo               # t0 = endereço de estado_jogo
    sw   a0, 0(t0)                     # troco o estado (no próximo quadro o laço chama a outra tela)
    la   t0, estado_timer              # t0 = endereço de estado_timer
    sw   zero, 0(t0)                   # a tela nova começa com o contador em 0
    j    limpar_teclas_novas           # esqueço as teclas novas (o mesmo ENTER não vale 2 vezes) e volto de lá

# piscar: a0 = 1 na metade "acesa" de um pisca-pisca de meio segundo
piscar:
    la   t0, tempo                     # t0 = endereço do tempo (quadros desde o começo)
    lw   t0, 0(t0)                     # t0 = tempo
    srli t0, t0, 5                     # divido por 32 (troca a cada 32 quadros, ~meio segundo)
    andi a0, t0, 1                     # fico só com o último bit: alterna 0, 1, 0, 1...
    xori a0, a0, 1                     # inverto, para começar aceso
    ret                                # volto (a0 = 1 aceso, 0 apagado)


# --------------------------------------------------------------------------
# estado_menu: mundo de blocos passando ao fundo, título e "PRESSIONE ENTER"
# --------------------------------------------------------------------------
estado_menu:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1

    # a câmera passeia devagar pelo mundo (vai e volta)
    la   t0, tempo                     # t0 = endereço do tempo
    lw   t1, 0(t0)                     # t1 = tempo
    srli t1, t1, 2                     # divido por 4: a câmera anda 1 pixel a cada 4 quadros
    li   t2, 1280                      # t2 = 2 x 640 (ida + volta; 640 = largura do mundo - 320)
    remu t1, t1, t2                    # t1 = posição dentro de uma ida e volta (0 a 1279)
    li   t2, 640                       # t2 = 640
    blt  t1, t2, me_cam                # se está na ida (menos de 640), a câmera é t1
    li   t3, 1280                      # senão está na volta:
    sub  t1, t3, t1                    # t1 = 1280 - t1 (vai voltando para o 0)
me_cam:
    la   t0, camera_x                  # t0 = endereço de camera_x
    sw   t1, 0(t0)                     # guardo a nova câmera
    la   t0, camera_ultimo             # t0 = endereço de camera_ultimo
    lw   t2, 0(t0)                     # t2 = câmera da última vez que desenhei o fundo
    beq  t1, t2, me_desenha            # se não mudou, não preciso redesenhar o fundo
    sw   t1, 0(t0)                     # mudou: guardo a câmera nova...
    call redesenhar_fundo              # ...e redesenho o fundo (céu, nuvens, prédios, blocos)

me_desenha:
    call frame_escondido               # a0 = frame que não está aparecendo
    mv   s1, a0                        # s1 = esse frame (vou desenhar tudo nele)
    call copiar_fundo                  # copio o fundo pronto para o frame

    # o jogador (retângulo vermelho) parado no meio
    la   a0, img_jogador               # a0 = imagem do jogador
    li   a1, 154                       # a1 = x (quase no meio da tela)
    li   a2, JOGADOR_Y_CHAO            # a2 = y (em pé no chão)
    li   a3, 0                         # a3 = sem espelhar
    mv   a4, s1                        # a4 = destino
    call desenhar_imagem               # desenho o jogador

    la   a0, txt_titulo_1              # a0 = "DEMO PARTE 1"
    li   a1, CENTRO                    # centralizado
    li   a2, 30                        # y = 30
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 3                         # escala 3 (letra grande)
    call desenhar_texto_sombra         # escrevo com sombra
    la   a0, txt_titulo_2              # a0 = "MOTOR DO JOGO E TELAS"
    li   a1, CENTRO                    # centralizado
    li   a2, 70                        # y = 70
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 2                         # escala 2
    call desenhar_texto_sombra         # escrevo com sombra
    la   a0, txt_subtitulo             # a0 = subtítulo
    li   a1, CENTRO                    # centralizado
    li   a2, 100                       # y = 100
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto_sombra         # escrevo com sombra
    call piscar                        # a0 = 1 se o pisca-pisca está aceso
    beqz a0, me_rodape                 # apagado: não escrevo o "PRESSIONE ENTER"
    la   a0, txt_pressione_enter       # a0 = "PRESSIONE ENTER"
    li   a1, CENTRO                    # centralizado
    li   a2, 134                       # y = 134
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 2                         # escala 2
    call desenhar_texto_sombra         # escrevo com sombra
me_rodape:
    la   a0, txt_rodape_menu           # a0 = rodapé
    li   a1, CENTRO                    # centralizado
    li   a2, 224                       # y = 224 (embaixo)
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto_sombra         # escrevo com sombra
    mv   a0, s1                        # a0 = destino
    call desenhar_estado               # escrevo "ESTADO 0: MENU" no canto
    call mostrar_frame                 # troco os frames: o que desenhei aparece

    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, me_fim                    # não: fico no menu
    la   t0, historia_pagina           # sim: t0 = endereço da página da história
    sw   zero, 0(t0)                   # a história começa na página 0
    li   a0, ESTADO_HISTORIA           # a0 = próximo estado
    call mudar_estado                  # troco para a história
me_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto para o laço principal


# --------------------------------------------------------------------------
# estado_historia: as telas de explicação
# --------------------------------------------------------------------------
estado_historia:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    call frame_escondido               # a0 = frame escondido
    mv   s1, a0                        # s1 = destino
    call copiar_fundo                  # o mundo parado, por trás
    li   a0, 12                        # x do painel
    li   a1, 20                        # y do painel
    li   a2, 296                       # largura do painel
    li   a3, 200                       # altura do painel
    li   a4, COR_PAINEL                # cor de dentro (azul-marinho)
    mv   a5, s1                        # destino
    li   a6, COR_AMARELO               # cor da borda
    call desenhar_painel               # desenho a caixa

    la   t0, historia_pagina           # t0 = endereço da página atual
    lw   t1, 0(t0)                     # t1 = página atual
    slli t1, t1, 2                     # t1 = página * 4 (cada endereço tem 4 bytes)
    la   t0, paginas_historia          # t0 = tabela com o texto de cada página
    add  t0, t0, t1                    # t0 = linha desta página
    lw   a0, 0(t0)                     # a0 = texto desta página
    li   a1, 26                        # x = 26
    li   a2, 32                        # y = 32
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo a página

    call piscar                        # pisca-pisca aceso?
    beqz a0, eh_mostra                 # apagado: não escrevo o "ENTER"
    la   a0, txt_enter_continuar       # a0 = "ENTER para continuar"
    li   a1, CENTRO                    # centralizado
    li   a2, 202                       # y = 202
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
eh_mostra:
    mv   a0, s1                        # a0 = destino
    call desenhar_estado               # "ESTADO 1: HISTÓRIA" no canto
    call mostrar_frame                 # mostro

    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, eh_fim                    # não: continuo nesta página
    la   t0, historia_pagina           # sim: t0 = endereço da página
    lw   t1, 0(t0)                     # t1 = página atual
    addi t1, t1, 1                     # passo para a próxima
    sw   t1, 0(t0)                     # guardo
    li   t2, HISTORIA_PAGINAS          # t2 = número de páginas
    blt  t1, t2, eh_fim                # se ainda tem página, fico na história
    call carregar_demo                 # acabou a explicação: deixo o mundo pronto
    li   a0, ESTADO_TRANSICAO          # próximo estado: transição
    call mudar_estado                  # troco
eh_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_transicao: "PARTE 1 / MOTOR E TELAS" antes de começar
# --------------------------------------------------------------------------
estado_transicao:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    call frame_escondido               # a0 = frame escondido
    mv   s1, a0                        # s1 = destino
    li   a1, COR_FUNDO_TRANSICAO       # a1 = azul escuro
    call preencher_frame               # pinto a tela inteira

    la   a0, txt_fase_nome             # a0 = "PARTE 1"
    li   a1, CENTRO                    # centralizado
    li   a2, 58                        # y = 58
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 2                         # escala 2
    call desenhar_texto_sombra         # escrevo
    la   a0, txt_fase_titulo           # a0 = "MOTOR E TELAS"
    li   a1, CENTRO                    # centralizado
    li   a2, 86                        # y = 86
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 3                         # escala 3
    call desenhar_texto_sombra         # escrevo
    la   a0, txt_fase_frase            # a0 = frase
    li   a1, CENTRO                    # centralizado
    li   a2, 140                       # y = 140
    li   a3, COR_CINZA                 # cinza
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
    call piscar                        # pisca-pisca aceso?
    beqz a0, et_mostra                 # apagado: pulo
    la   a0, txt_enter_comecar         # a0 = "ENTER para começar"
    li   a1, CENTRO                    # centralizado
    li   a2, 200                       # y = 200
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
et_mostra:
    mv   a0, s1                        # a0 = destino
    call desenhar_estado               # "ESTADO 2: TRANSIÇÃO" no canto
    call mostrar_frame                 # mostro

    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, et_fim                    # não: fico aqui
    la   t0, camera_ultimo             # sim: forço o fundo a ser redesenhado
    li   t1, 99999                     # (99999 nunca é igual à câmera)
    sw   t1, 0(t0)                     # guardo
    li   a0, ESTADO_JOGANDO            # próximo estado: jogando
    call mudar_estado                  # troco
et_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_jogando: um quadro de jogo
#   Com double buffering (normal): desenho no frame escondido e troco no fim.
#   Sem double buffering (tecla B): desenho direto no frame que está
#   aparecendo, e dá para ver a tela piscando enquanto é montada.
# --------------------------------------------------------------------------
estado_jogando:
    addi sp, sp, -4                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    call atualizar_demo                # leio as teclas da demo e mexo o jogador (demo.s)
    call atualizar_camera              # a câmera segue o jogador (redesenha o fundo se mexeu)
    la   t0, modo_buffer               # t0 = endereço de modo_buffer
    lw   t0, 0(t0)                     # t0 = 1 ligado, 0 desligado
    beqz t0, ej_sem_buffer             # desligado: vou para o jeito "errado"
    call frame_escondido               # ligado: a0 = frame escondido
    call desenhar_cena                 # desenho a cena nele (ninguém vê sendo montado)
    call mostrar_frame                 # troco: a cena aparece pronta, de uma vez
    j    ej_fim                        # terminei
ej_sem_buffer:
    la   t0, frame_visivel             # t0 = endereço de frame_visivel
    lw   t1, 0(t0)                     # t1 = frame que está aparecendo (0 ou 1)
    slli t1, t1, 20                    # t1 = 0 ou 0x100000
    li   a0, VIDEO_FRAME0              # a0 = 0xFF000000
    add  a0, a0, t1                    # a0 = endereço do frame VISÍVEL
    call desenhar_cena                 # desenho direto nele (sem trocar frames)
ej_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    addi sp, sp, 4                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_exemplo (estados 4, 8 e 9): no jogo completo, essas posições da
#   tabela_estados apontam para PERGUNTA, PORTA e CINEMA. Na demo elas
#   apontam todas para esta rotina, que explica o que seria cada uma.
# --------------------------------------------------------------------------
estado_exemplo:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    call frame_escondido               # a0 = frame escondido
    mv   s1, a0                        # s1 = destino
    call desenhar_cena                 # o mundo parado por trás
    li   a0, 24                        # x do painel
    li   a1, 40                        # y do painel
    li   a2, 272                       # largura
    li   a3, 156                       # altura
    li   a4, COR_PAINEL                # cor de dentro
    mv   a5, s1                        # destino
    li   a6, COR_AMARELO               # borda amarela
    call desenhar_painel               # desenho a caixa
    la   t0, estado_jogo               # t0 = endereço do estado
    lw   t1, 0(t0)                     # t1 = estado atual (4, 8 ou 9)
    slli t1, t1, 2                     # t1 = estado * 4
    la   t0, textos_exemplo            # t0 = tabela de textos
    add  t0, t0, t1                    # t0 = linha deste estado
    lw   a0, 0(t0)                     # a0 = texto deste estado
    li   a1, 38                        # x = 38
    li   a2, 52                        # y = 52
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
    call piscar                        # pisca-pisca aceso?
    beqz a0, ex_mostra                 # apagado: pulo
    la   a0, txt_enter_voltar          # a0 = "ENTER volta para o jogo"
    li   a1, CENTRO                    # centralizado
    li   a2, 176                       # y = 176
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
ex_mostra:
    call mostrar_frame                 # mostro
    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, ex_fim                    # não: fico aqui
    li   a0, ESTADO_JOGANDO            # sim: volto a jogar
    call mudar_estado                  # troco
ex_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_morte: o jogador dá um pulo e cai para fora da tela; depois GAME OVER
# --------------------------------------------------------------------------
estado_morte:
    addi sp, sp, -4                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    la   t0, estado_timer              # t0 = endereço de estado_timer
    lw   t1, 0(t0)                     # t1 = quadros desde que morreu (t)
    mul  t2, t1, t1                    # t2 = t * t
    srai t2, t2, 4                     # t2 = t * t / 16 (a queda vai acelerando)
    li   t3, 3                         # t3 = 3
    mul  t3, t3, t1                    # t3 = 3 * t (o impulso para cima)
    sub  t2, t2, t3                    # t2 = t*t/16 - 3*t: primeiro sobe, depois cai
    la   t0, jogador_desloc_y          # t0 = endereço do deslocamento do jogador
    sw   t2, 0(t0)                     # guardo
    call frame_escondido               # a0 = frame escondido
    call desenhar_cena                 # desenho a cena
    call mostrar_frame                 # mostro
    la   t0, estado_timer              # t0 = endereço de estado_timer
    lw   t1, 0(t0)                     # t1 = quadros desde que morreu
    li   t2, MORTE_QUADROS             # t2 = 120 (2 segundos)
    blt  t1, t2, emo_fim               # ainda não acabou a animação: fico aqui
    li   a0, ESTADO_GAME_OVER          # acabou: GAME OVER
    call mudar_estado                  # troco
emo_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    addi sp, sp, 4                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_game_over: tela preta com GAME OVER; ENTER recomeça
# --------------------------------------------------------------------------
estado_game_over:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    call frame_escondido               # a0 = frame escondido
    mv   s1, a0                        # s1 = destino
    li   a1, COR_PRETO                 # a1 = preto
    call preencher_frame               # pinto a tela de preto
    la   a0, txt_game_over             # a0 = "GAME OVER"
    li   a1, CENTRO                    # centralizado
    li   a2, 84                        # y = 84
    li   a3, COR_VERMELHO_CLARO        # vermelho
    mv   a4, s1                        # destino
    li   a5, 3                         # escala 3
    call desenhar_texto_sombra         # escrevo
    la   a0, txt_game_over_dica        # a0 = dica
    li   a1, CENTRO                    # centralizado
    li   a2, 150                       # y = 150
    li   a3, COR_CINZA                 # cinza
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
    mv   a0, s1                        # a0 = destino
    call desenhar_estado               # "ESTADO 6: GAME OVER" no canto
    call mostrar_frame                 # mostro
    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, ego_fim                   # não: fico aqui
    call carregar_demo                 # sim: recomeço o mundo
    li   a0, ESTADO_TRANSICAO          # vou para a transição
    call mudar_estado                  # troco
ego_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# estado_concluida: "concluída"; ENTER volta para o menu
# --------------------------------------------------------------------------
estado_concluida:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    call frame_escondido               # a0 = frame escondido
    mv   s1, a0                        # s1 = destino
    call desenhar_cena                 # o mundo parado por trás
    li   a0, 30                        # x do painel
    li   a1, 56                        # y do painel
    li   a2, 260                       # largura
    li   a3, 128                       # altura
    li   a4, COR_PAINEL                # cor de dentro
    mv   a5, s1                        # destino
    li   a6, COR_VERDE                 # borda verde
    call desenhar_painel               # desenho a caixa
    la   a0, txt_concluida             # a0 = texto de concluída
    li   a1, CENTRO                    # centralizado
    li   a2, 68                        # y = 68
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
    la   t0, estado_timer              # t0 = endereço de estado_timer
    lw   t0, 0(t0)                     # t0 = quadros nesta tela
    li   t1, ESPERA_ENTER              # t1 = 40
    blt  t0, t1, ec_mostra             # nos primeiros 40 quadros não mostro o ENTER
    call piscar                        # pisca-pisca aceso?
    beqz a0, ec_mostra                 # apagado: pulo
    la   a0, txt_enter_menu            # a0 = "ENTER volta ao menu"
    li   a1, CENTRO                    # centralizado
    li   a2, 166                       # y = 166
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo
ec_mostra:
    call mostrar_frame                 # mostro
    la   t0, estado_timer              # t0 = endereço de estado_timer
    lw   t0, 0(t0)                     # t0 = quadros nesta tela
    li   t1, ESPERA_ENTER              # t1 = 40
    blt  t0, t1, ec_fim                # ainda é cedo: ignoro o ENTER (evita pular sem querer)
    li   a0, T_ENTER                   # a0 = bit do ENTER
    call tecla_nova                    # acabou de apertar ENTER?
    beqz a0, ec_fim                    # não: fico aqui
    call carregar_demo                 # sim: recomeço o mundo
    li   a0, ESTADO_MENU               # e volto para o menu
    call mudar_estado                  # troco
ec_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_estado: escreve "ESTADO n: NOME" no canto de cima, à direita
#   a0 = destino.  Serve para ver a máquina de estados trocando de tela.
# --------------------------------------------------------------------------
desenhar_estado:
    addi sp, sp, -12                   # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2
    mv   s1, a0                        # s1 = destino
    la   t0, estado_jogo               # t0 = endereço do estado
    lw   t1, 0(t0)                     # t1 = estado atual
    slli t1, t1, 2                     # t1 = estado * 4
    la   t0, nomes_estados             # t0 = tabela com o nome de cada estado
    add  t0, t0, t1                    # t0 = linha deste estado
    lw   s2, 0(t0)                     # s2 = texto "ESTADO n: NOME"
    mv   a0, s2                        # a0 = texto
    call largura_linha                 # a0 = quantas letras ele tem
    li   t0, LARG_LETRA                # t0 = 6
    mul  t0, t0, a0                    # t0 = largura em pixels
    li   a1, 314                       # a1 = 314 (borda direita com margem)
    sub  a1, a1, t0                    # a1 = x para o texto terminar na borda direita
    mv   a0, s2                        # a0 = texto
    li   a2, 5                         # y = 5
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto_sombra         # escrevo com sombra
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    addi sp, sp, 12                    # fecho o espaço da pilha
    ret                                # volto
