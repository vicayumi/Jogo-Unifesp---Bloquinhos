############################################################################
#  DEMO DA PARTE 1 - MOTOR DO JOGO E TELAS  (Assembly RISC-V, simulador FPGRARS)
#
#  Esta demo usa o MESMO código do jogo "O Estudante da UNIFESP" para:
#    - o laço principal (loop_jogo), que roda 60 vezes por segundo
#    - a máquina de estados (tabela_estados): menu, história, jogo, morte...
#    - o teclado (ler_teclado): teclas "seguradas" e teclas "novas"
#    - o vídeo: double buffering, desenhar imagem, desenhar mapa, copiar fundo
#    - o texto: fonte própria, sem ecall
#  O que mudou: no lugar do cenário e dos monstros, o mundo agora é só de BLOCOS.
#  Tem também um painel (tecla H) mostrando o motor funcionando por dentro.
#
#  Palavras que eu uso nos comentários:
#    quadro = cada volta do laço principal (uma "foto" do jogo)
#    frame  = uma das duas telas de vídeo que existem na memória
#
#  Controles:  A / D ou setas = andar        W / ESPAÇO / seta p/ cima = pular
#              H = painel do motor    B = liga/desliga o double buffering
#              L = câmera lenta
#              N = morrer     C = concluir    4, 8, 9 = telas de outros estados
#              ENTER = confirmar/avançar       ESC = sair
############################################################################

# ------------------------------ constantes --------------------------------
.eqv LARGURA_TELA     320            # largura da tela, em pixels
.eqv ALTURA_TELA      240            # altura da tela, em pixels
.eqv TAMANHO_TELA     76800          # 320 * 240: quantos bytes tem uma tela (1 byte por pixel)
.eqv TAM_BLOCO        16             # cada bloco do mapa tem 16 x 16 pixels
.eqv COLUNAS_TELA     20             # 320 / 16: quantos blocos cabem na largura da tela
.eqv LINHAS_TELA      15             # 240 / 16: quantos blocos cabem na altura da tela

.eqv VIDEO_FRAME0     0xFF000000     # endereço do frame 0 de vídeo (o frame 1 fica 0x100000 depois)
.eqv SELETOR_FRAME    0xFF200604     # escrevo 0 ou 1 aqui para escolher qual frame aparece na janela

.eqv MS_POR_QUADRO    16             # cada quadro dura 16 ms (mais ou menos 60 quadros por segundo)
.eqv MS_CAMERA_LENTA  250            # na câmera lenta cada quadro dura 250 ms (4 quadros por segundo)
.eqv ATRASO_SEM_BUFFER 6             # ms de espera de propósito quando o double buffering está desligado
.eqv NUVEM_VOLTA      480            # a nuvem dá a volta depois de andar isto (pixels)

# cores (formato BBGGGRRR: 2 bits de azul, 3 de verde, 3 de vermelho)
.eqv COR_TRANSPARENTE 0xC7           # pixel com esta cor não é desenhado
.eqv COR_PRETO        0x00           # preto
.eqv COR_BRANCO       0xFF           # branco
.eqv COR_AMARELO      0x3F           # amarelo
.eqv COR_CINZA        0xB6           # cinza claro
.eqv COR_VERDE        0x38           # verde
.eqv COR_VERMELHO_CLARO 0x17         # vermelho
.eqv COR_PAINEL       0x49           # azul-marinho das caixas de texto
.eqv COR_FUNDO_TRANSICAO 0x40        # azul escuro da tela de transição
.eqv COR_CEU          0xF0           # azul-claro do céu do cenário de blocos

# ---- teclado (veja rotinas/teclado.s) ----
.eqv MAPA_TECLAS   0xFF200520        # começo do mapa de bits das teclas (1 bit por tecla)
.eqv KD_CONTROLE   0xFF200000        # bit 0 = "tem um caractere digitado esperando"

.eqv SC_ESC        1                 # scancode (número) da tecla ESC
.eqv SC_4          5                 # scancode da tecla 4
.eqv SC_8          9                 # scancode da tecla 8
.eqv SC_9          10                # scancode da tecla 9
.eqv SC_W          17                # scancode da tecla W
.eqv SC_ENTER      28                # scancode da tecla ENTER
.eqv SC_A          30                # scancode da tecla A
.eqv SC_D          32                # scancode da tecla D
.eqv SC_H          35                # scancode da tecla H
.eqv SC_L          38                # scancode da tecla L
.eqv SC_C          46                # scancode da tecla C
.eqv SC_B          48                # scancode da tecla B
.eqv SC_N          49                # scancode da tecla N
.eqv SC_ESPACO     57                # scancode da barra de espaço
.eqv SC_CIMA_WIN   72                # seta para cima no Windows
.eqv SC_ESQ_WIN    75                # seta esquerda no Windows
.eqv SC_DIR_WIN    77                # seta direita no Windows
.eqv SC_CIMA_LINUX 103               # seta para cima no Linux
.eqv SC_ESQ_LINUX  105               # seta esquerda no Linux
.eqv SC_DIR_LINUX  106               # seta direita no Linux

# bits das teclas do jogo (cada tecla é um bit diferente, por isso são potências de 2)
.eqv T_ESQ         1                 # bit 0: A ou seta esquerda
.eqv T_DIR         2                 # bit 1: D ou seta direita
.eqv T_PULO        4                 # bit 2: W, ESPAÇO ou seta para cima
.eqv T_ENTER       8                 # bit 3: ENTER
.eqv T_ESC         16                # bit 4: ESC
.eqv T_BUFFER      32                # bit 5: B (liga/desliga o double buffering)
.eqv T_LENTO       64                # bit 6: L (câmera lenta)
.eqv T_MORRER      128               # bit 7: N (morrer)
.eqv T_CONCLUIR    256               # bit 8: C (concluir)
.eqv T_EX4         512               # bit 9: tecla 4 (tela de exemplo PERGUNTA)
.eqv T_EX8         1024              # bit 10: tecla 8 (tela de exemplo PORTA)
.eqv T_EX9         2048              # bit 11: tecla 9 (tela de exemplo CINEMA)
.eqv T_PAINEL      4096              # bit 12: H (mostra/esconde o painel do motor)

# ---- jogador e mundo da demo ----
.eqv VEL_ANDAR        3              # o jogador anda 3 pixels por quadro
.eqv JOGADOR_X_INICIAL 40            # x do jogador quando a demo começa
.eqv JOGADOR_Y_CHAO   180            # y do jogador em pé no chão (o chão começa em y = 208 e o jogador tem 28 de altura)
.eqv JOGADOR_ALT      28             # altura do desenho do jogador (retângulo vermelho)
.eqv PULO_QUADROS     24             # o pulinho dura 24 quadros
.eqv MORTE_QUADROS    120            # a animação de morte dura 120 quadros (2 segundos)
.eqv LUZ_QUADROS      20             # a luz de "tecla nova" fica acesa 20 quadros
.eqv ESPERA_ENTER     40             # a tela CONCLUÍDA ignora o ENTER nos primeiros 40 quadros

# ---- estados do jogo (posição de cada tela na tabela_estados) ----
.eqv ESTADO_MENU      0              # tela inicial
.eqv ESTADO_HISTORIA  1              # explicação da demo
.eqv ESTADO_TRANSICAO 2              # nome da "fase" antes de começar
.eqv ESTADO_JOGANDO   3              # o jogo em si
.eqv ESTADO_PERGUNTA  4              # (no jogo completo é a pergunta do chefão)
.eqv ESTADO_MORTE     5              # animação de morte
.eqv ESTADO_GAME_OVER 6              # tela de GAME OVER
.eqv ESTADO_CONCLUIDA 7              # tela de fase concluída
.eqv ESTADO_PORTA     8              # (no jogo completo é a entrada pela porta da UNIFESP)
.eqv ESTADO_CINEMA    9              # (no jogo completo é o filminho do golpe final)

# ------------------------------ variáveis ---------------------------------
.data                                # daqui para baixo é área de dados (variáveis e tabelas)
.align 2                             # alinho em múltiplo de 4 bytes (lw e sw exigem isso)
fundo:            .space TAMANHO_TELA   # buffer com o cenário já desenhado (copio ele a cada quadro)

estado_jogo:      .word ESTADO_MENU  # número da tela atual (começa no menu)
estado_timer:     .word 0            # quantos quadros se passaram desde que a tela atual começou
tempo:            .word 0            # quantos quadros se passaram desde que o programa abriu
quadro_inicio:    .word 0            # horário (ms) em que o quadro atual começou
quadro_trabalho:  .word 0            # quanto tempo (ms) o último quadro gastou trabalhando
espera_ms:        .word MS_POR_QUADRO   # duração de cada quadro em ms (16 normal, 250 na câmera lenta)
frame_visivel:    .word 0            # qual frame está aparecendo agora (0 ou 1)
modo_buffer:      .word 1            # 1 = double buffering ligado, 0 = desligado

jogador_x:        .word 0            # posição x do jogador NO MUNDO (pixels)
jogador_y:        .word 0            # posição y do jogador (pixels)
jogador_espelhar: .word 0            # 0 = olhando para a direita, 1 = para a esquerda
jogador_pulo:     .word 0            # 0 = no chão; 1 a 24 = quadro do pulinho
jogador_desloc_y: .word 0            # quanto o jogador está acima (-) ou abaixo (+) da posição jogador_y
painel_ligado:    .word 0            # 1 = painel do motor aparece na tela (tecla H), 0 = escondido
luzes_nova:       .word 0, 0, 0, 0   # contadores das 4 luzes de "tecla nova" do painel

mapa_atual:       .word 0            # endereço do mapa que está sendo usado
camera_x:         .word 0            # pixel do mundo que fica na borda esquerda da tela
camera_ultimo:    .word 99999        # camera_x da última vez que redesenhei o fundo
nuvem_x:          .word 0            # quanto a nuvem já andou sozinha
nuvem_ultimo:     .word 0            # nuvem_x da última vez que redesenhei o fundo

# tabela de estados: o endereço da rotina de cada tela, na ordem dos números ESTADO_*
tabela_estados:
.word estado_menu, estado_historia, estado_transicao, estado_jogando   # estados 0, 1, 2 e 3
.word estado_exemplo, estado_morte, estado_game_over, estado_concluida # estados 4, 5, 6 e 7
.word estado_exemplo, estado_exemplo                                   # estados 8 e 9

# ------------------------------ programa ----------------------------------
.text                                # daqui para baixo é código
main:
    call montar_desenhos               # troco as letras dos desenhos pelas cores (roda só 1 vez, rotinas/desenhos.s)
    call carregar_demo                 # deixo o jogador, o mapa e a câmera prontos no começo (rotinas/demo.s)

loop_jogo:                             # >>> aqui começa cada quadro do jogo <<<
    csrr t0, time                      # leio o relógio (em ms) sem usar ecall; início deste quadro
    la   t1, quadro_inicio             # t1 = endereço da variável quadro_inicio
    sw   t0, 0(t1)                     # guardo o horário de início do quadro nessa variável

    call ler_teclado                   # leio o teclado (atualiza teclas_agora, teclas_antes e teclas_novas)
    li   a0, T_ESC                     # a0 = bit da tecla ESC (argumento da próxima rotina)
    call tecla_segurada                # pergunto se o ESC está apertado (a0 volta 1 se sim, 0 se não)
    beqz a0, lj_contadores             # se não está apertado (a0 = 0), pulo para lj_contadores
    li   a7, 10                        # a7 = 10 é o número do serviço "encerrar o programa"
    ecall                              # chamo o sistema: o programa termina aqui

lj_contadores:
    la   t0, tempo                     # t0 = endereço da variável tempo
    lw   t1, 0(t0)                     # t1 = valor atual do tempo
    addi t1, t1, 1                     # somo 1 (passou mais um quadro)
    sw   t1, 0(t0)                     # guardo o tempo de volta
    andi t2, t1, 7                     # t2 = tempo % 8 (resto da divisão por 8)
    bnez t2, lj_estado                 # se não for múltiplo de 8, pulo a parte da nuvem
    la   t0, nuvem_x                   # t0 = endereço da variável nuvem_x
    lw   t3, 0(t0)                     # t3 = quanto a nuvem já andou
    addi t3, t3, 1                     # a nuvem anda 1 pixel (1 pixel a cada 8 quadros)
    li   t4, NUVEM_VOLTA               # t4 = limite antes de dar a volta
    blt  t3, t4, lj_nuvem              # se ainda não chegou no limite, pulo para guardar
    li   t3, 0                         # chegou no limite: a nuvem volta para o começo
lj_nuvem:
    sw   t3, 0(t0)                     # guardo a nova posição da nuvem

lj_estado:
    la   t0, estado_timer              # t0 = endereço do estado_timer
    lw   t1, 0(t0)                     # t1 = quadros desde que a tela atual começou
    addi t1, t1, 1                     # somo 1
    sw   t1, 0(t0)                     # guardo de volta
    la   t0, estado_jogo               # t0 = endereço da variável estado_jogo
    lw   t1, 0(t0)                     # t1 = número da tela atual (0 a 9)
    slli t1, t1, 2                     # multiplico por 4 (cada endereço da tabela tem 4 bytes)
    la   t0, tabela_estados            # t0 = endereço do começo da tabela de estados
    add  t0, t0, t1                    # t0 = endereço da linha da tabela que é desta tela
    lw   t0, 0(t0)                     # t0 = endereço da rotina desta tela
    jalr ra, t0, 0                     # chamo a rotina da tela atual (ra guarda para onde voltar)

    csrr t0, time                      # leio o relógio de novo: o trabalho do quadro terminou
    la   t1, quadro_inicio             # t1 = endereço de quadro_inicio
    lw   t1, 0(t1)                     # t1 = horário em que o quadro começou
    sub  t0, t0, t1                    # t0 = quantos ms eu gastei neste quadro
    la   t1, quadro_trabalho           # t1 = endereço de quadro_trabalho
    sw   t0, 0(t1)                     # guardo (o painel da demo mostra esse número)

    # Espera o resto do tempo do quadro (espera "ocupada": fico repetindo o teste, sem ecall)
lj_espera:
    csrr t0, time                      # leio o relógio
    la   t1, quadro_inicio             # t1 = endereço de quadro_inicio
    lw   t1, 0(t1)                     # t1 = horário em que o quadro começou
    sub  t0, t0, t1                    # t0 = ms que já passaram neste quadro
    la   t1, espera_ms                 # t1 = endereço de espera_ms
    lw   t1, 0(t1)                     # t1 = duração que cada quadro deve ter (16 ms ou 250 ms)
    blt  t0, t1, lj_espera             # se ainda não deu o tempo, volto a testar
    j    loop_jogo                     # deu o tempo: volto para o começo e começo o próximo quadro


# --------------------------------------------------------------------------
# frame_escondido: devolve em a0 o endereço do frame de vídeo que NÃO está aparecendo
# --------------------------------------------------------------------------
frame_escondido:
    la   t0, frame_visivel             # t0 = endereço da variável frame_visivel
    lw   t1, 0(t0)                     # t1 = qual frame está visível (0 ou 1)
    xori t1, t1, 1                     # inverto o bit: 0 vira 1 e 1 vira 0 (o escondido é o outro)
    slli t1, t1, 20                    # multiplico por 0x100000 (1 << 20): vira 0 ou 0x100000
    li   a0, VIDEO_FRAME0              # a0 = 0xFF000000, o endereço do frame 0
    add  a0, a0, t1                    # a0 vira 0xFF000000 (frame 0) ou 0xFF100000 (frame 1)
    ret                                # volto para quem me chamou (o resultado está em a0)

# mostrar_frame: troca os frames (o que acabei de desenhar passa a aparecer)
mostrar_frame:
    la   t0, frame_visivel             # t0 = endereço da variável frame_visivel
    lw   t1, 0(t0)                     # t1 = 0 ou 1 (frame que aparece agora)
    xori t1, t1, 1                     # inverto: o escondido vira o visível
    sw   t1, 0(t0)                     # guardo qual é o novo frame visível
    li   t0, SELETOR_FRAME             # t0 = 0xFF200604, endereço do seletor de frame
    sb   t1, 0(t0)                     # escrevo 0 ou 1 aqui: a janela passa a mostrar esse frame
    ret                                # volto para quem me chamou

# --------------------------------------------------------------------------
# preencher_frame: pinta uma tela inteira de uma cor só
#   a0 = endereço da tela     a1 = cor (1 byte)
# --------------------------------------------------------------------------
preencher_frame:
    andi a1, a1, 255                   # garanto que a cor tem só 8 bits
    slli t0, a1, 8                     # t0 = cor deslocada 8 bits para a esquerda
    or   a1, a1, t0                    # a1 = cor repetida 2 vezes (2 pixels)
    slli t0, a1, 16                    # t0 = esses 2 pixels deslocados 16 bits
    or   a1, a1, t0                    # a1 = cor repetida 4 vezes (4 pixels numa word)
    li   t1, TAMANHO_TELA              # t1 = 76800, tamanho da tela em bytes
    add  t1, a0, t1                    # t1 = endereço do fim da tela
pf_loop:
    sw   a1, 0(a0)                     # gravo 4 pixels de uma vez (1 word)
    addi a0, a0, 4                     # ando 4 bytes para frente
    blt  a0, t1, pf_loop               # se ainda não cheguei no fim da tela, repito
    ret                                # terminei: volto para quem me chamou


# ------------------------------ outros arquivos ---------------------------
.include "rotinas/teclado.s"           # leitura do teclado
.include "rotinas/video.s"             # desenhar imagem, desenhar mapa, copiar fundo
.include "rotinas/texto.s"             # texto na tela e caixas (painéis)
.include "rotinas/desenhos.s"          # montar_desenhos: letras viram cores
.include "rotinas/telas.s"             # as telas (estados) do jogo
.include "rotinas/demo.s"              # jogador, câmera, mundo de blocos e painel da demo
.include "dados/fonte.s"               # a fonte (letras desenhadas em texto)
.include "dados/textos.s"              # todos os textos da demo
.include "dados/graficos.s"            # blocos, jogador, nuvem e mapas
