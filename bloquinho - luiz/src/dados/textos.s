############################################################################
#  TEXTOS DA DEMO
#  Escritos normalmente, com acento: o assembler guarda em UTF-8 e
#  proximo_caractere (rotinas/texto.s) converte. '\n' = próxima linha.
#  Cada letra tem 6 pixels de largura: numa linha de 320 cabem 53 letras.
############################################################################

.data                                  # área de dados

# ---- menu ----
txt_titulo_1:        .string "DEMO PARTE 1"                       # título grande
txt_titulo_2:        .string "MOTOR DO JOGO E TELAS"              # segunda linha do título
txt_subtitulo:       .string "O Estudante da UNIFESP · só com blocos"   # subtítulo
txt_pressione_enter: .string "PRESSIONE ENTER"                    # pisca no menu
txt_rodape_menu:     .string "ESC sai a qualquer momento"         # rodapé do menu

# ---- história (2 páginas) ----
txt_historia_1:                        # página 1: o que a demo mostra
.string "O QUE ESTA DEMO MOSTRA\n\nEsta é a minha parte do jogo: o MOTOR e as\nTELAS, com o mesmo código do jogo original.\nO cenário virou só blocos.\n\n· laço principal: 60 quadros por segundo\n· máquina de estados (tabela_estados)\n· teclado: teclas seguradas e teclas novas\n· double buffering com 2 frames de vídeo\n· fundo pronto copiado a cada quadro\n· texto com fonte própria, sem ecall"   # o texto (cada \n pula uma linha)
txt_historia_2:                        # página 2: controles
.string "CONTROLES\n\nA / D ou setas ....... andar\nW / ESPAÇO ........... pular\nH .... painel do motor (variáveis ao vivo)\nB .... liga/desliga o double buffering\nL .... câmera lenta (quadro de 250 ms)\nN .... morrer        C .... concluir\n4, 8, 9 .. estados do jogo completo\nENTER .. avança      ESC .. sai\n\nNo canto de cima aparece o estado atual."   # o texto (cada \n pula uma linha)
txt_enter_continuar: .string "ENTER para continuar"              # rodapé da história

# ---- transição ----
txt_fase_nome:       .string "PARTE 1"                            # linha de cima
txt_fase_titulo:     .string "MOTOR E TELAS"                      # nome grande
txt_fase_frase:      .string "Pessoa 1: laço principal, estados, teclado e vídeo"   # frase
txt_enter_comecar:   .string "ENTER para começar"                 # pisca embaixo

# ---- jogando ----
txt_dica_jogo:       .string "H painel  B buffer  L lento  N morre  C conclui"   # dica em cima do chão

# ---- telas de exemplo (estados 4, 8 e 9) ----
txt_exemplo_4:                         # estado 4
.string "ESTADO 4: PERGUNTA\n\nNo jogo completo, aqui o chefão faz uma\npergunta de múltipla escolha.\n\nNa demo, as posições 4, 8 e 9 da\ntabela_estados apontam para esta mesma\nrotina. O laço principal não muda nada:\nele só faz jalr para o endereço que\nestá na tabela."   # o texto (cada \n pula uma linha)
txt_exemplo_8:                         # estado 8
.string "ESTADO 8: PORTA\n\nNo jogo completo, o estudante entra\npela porta da UNIFESP no fim do treino.\n\nNa demo, as posições 4, 8 e 9 da\ntabela_estados apontam para esta mesma\nrotina. O laço principal não muda nada:\nele só faz jalr para o endereço que\nestá na tabela."   # o texto (cada \n pula uma linha)
txt_exemplo_9:                         # estado 9
.string "ESTADO 9: CINEMA\n\nNo jogo completo, é o filminho do\ngolpe final contra o chefão.\n\nNa demo, as posições 4, 8 e 9 da\ntabela_estados apontam para esta mesma\nrotina. O laço principal não muda nada:\nele só faz jalr para o endereço que\nestá na tabela."   # o texto (cada \n pula uma linha)
txt_enter_voltar:    .string "ENTER volta para o jogo"            # rodapé das telas de exemplo

# ---- game over e concluída ----
txt_game_over:       .string "GAME OVER"                          # título do game over
txt_game_over_dica:  .string "ENTER recomeça a demo"              # dica do game over
txt_concluida:                         # texto da tela de concluída
.string "CONCLUÍDA!\n\nNo jogo completo, aqui o estudante\npassou de matéria e ia para a próxima.\n\nAqui o ENTER volta ao estado 0 (MENU):\nmudar_estado só troca um número."   # o texto (cada \n pula uma linha)
txt_enter_menu:      .string "ENTER volta ao menu"                # pisca na concluída

# ---- painel do motor ----
txt_p_titulo:        .string "MOTOR DO JOGO  (H esconde)"         # título do painel
txt_p_quadro:        .string "quadro (tempo): "                   # rótulo
txt_p_estado:        .string "estado_jogo: "                      # rótulo
txt_p_frame:         .string "frame visível: "                    # rótulo
txt_p_buffer:        .string "double buffer (B): "                # rótulo
txt_p_trabalho:      .string "trabalho (ms): "                    # rótulo
txt_p_duracao:       .string "duração (L, ms): "                  # rótulo
txt_p_camera:        .string "camera_x: "                         # rótulo
txt_p_agora:         .string "agora: "                            # rótulo
txt_p_novas:         .string "novas: "                            # rótulo
txt_ligado:          .string "LIGADO"                             # valor
txt_desligado:       .string "DESLIGADO"                          # valor
txt_l_esq:           .string "ESQ"                                # nome da luz 0
txt_l_dir:           .string "DIR"                                # nome da luz 1
txt_l_pulo:          .string "PULO"                               # nome da luz 2
txt_l_enter:         .string "ENTER"                              # nome da luz 3
txt_p_legenda:       .string "verde = nova\namarelo = segurada"  # legenda das luzes (2 linhas)
txt_p_teclas:        .string "teclas (bits):"                     # título da coluna do teclado

# ---- nome de cada estado (aparece no canto de cima) ----
txt_e0:              .string "ESTADO 0: MENU"                     # estado 0
txt_e1:              .string "ESTADO 1: HISTÓRIA"                 # estado 1
txt_e2:              .string "ESTADO 2: TRANSIÇÃO"                # estado 2
txt_e3:              .string "ESTADO 3: JOGANDO"                  # estado 3
txt_e4:              .string "ESTADO 4: PERGUNTA"                 # estado 4
txt_e5:              .string "ESTADO 5: MORTE"                    # estado 5
txt_e6:              .string "ESTADO 6: GAME OVER"                # estado 6
txt_e7:              .string "ESTADO 7: CONCLUÍDA"                # estado 7
txt_e8:              .string "ESTADO 8: PORTA"                    # estado 8
txt_e9:              .string "ESTADO 9: CINEMA"                   # estado 9
.align 2                               # alinho em 4 bytes antes da tabela de words
nomes_estados:                         # tabela: número do estado -> texto
.word txt_e0, txt_e1, txt_e2, txt_e3, txt_e4                      # estados 0 a 4
.word txt_e5, txt_e6, txt_e7, txt_e8, txt_e9                      # estados 5 a 9
