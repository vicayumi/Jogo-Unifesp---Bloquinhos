############################################################################
#  CONSTANTES (.eqv)
#
#  Ficam todas aqui, no começo, porque o montador lê o texto de cima para
#  baixo: uma .eqv só pode ser usada DEPOIS da linha que a define.
#  Atenção: o FPGRARS não faz contas nos operandos ("-JOG_VEL", "CB_VIDA+4"
#  dão erro). Se precisar do negativo, crie outra .eqv ou use sub/neg.
############################################################################

# ------------------------- tela (motor) -----------------------------------
.eqv LARGURA_TELA     320
.eqv ALTURA_TELA      240
.eqv TAMANHO_TELA     76800            # 320 * 240 (1 byte por pixel)
.eqv VIDEO_FRAME0     0xFF000000       # frame 0; o frame 1 fica em 0xFF100000
.eqv SELETOR_FRAME    0xFF200604       # byte que escolhe qual frame aparece
.eqv MS_POR_QUADRO    16               # ~60 quadros por segundo

.eqv PRETO            0x00
.eqv BRANCO           0xFF
.eqv CINZA            0xA4             # BB=10 GGG=100 RRR=100 (cinza médio)

# ------------------------- teclado ----------------------------------------
.eqv MAPA_TECLAS      0xFF200520       # 1 bit por tecla (byte = scancode/8, bit = scancode%8)

.eqv SC_ESC           1
.eqv SC_1             2
.eqv SC_2             3
.eqv SC_3             4
.eqv SC_W             17
.eqv SC_E             18
.eqv SC_T             20
.eqv SC_ENTER         28
.eqv SC_A             30
.eqv SC_D             32
.eqv SC_C             46
.eqv SC_ESPACO        57

# bits de teclas_agora / teclas_novas
.eqv T_ESQ            1
.eqv T_DIR            2
.eqv T_PULO           4
.eqv T_CENA1          8
.eqv T_CENA2          16
.eqv T_CENA3          32
.eqv T_CERTO          64
.eqv T_ERRADO         128
.eqv T_ENTER          256
.eqv T_TEMPO          512
.eqv T_ESC            1024

# ------------------------- estados do jogo --------------------------------
.eqv ESTADO_JOGO      0
.eqv ESTADO_PERGUNTA  1
.eqv ESTADO_CINEMA    2

# ------------------------- mundo e jogador (emprestado.s) -----------------
.eqv CHAO_Y           200              # topo da plataforma
.eqv PLAT_ALT         8
.eqv BANDEIRA_X       96               # passou daqui: filminho
.eqv BANDEIRA_CENA    3                # qual cena a bandeira passa
.eqv ARENA_X          176              # passou daqui: o chefão aparece

.eqv JOG_TAM          16               # o estudante é um quadrado 16 x 16
.eqv JOG_X0           16
.eqv JOG_Y0           184              # CHAO_Y - JOG_TAM
.eqv JOG_X_MAX        304              # 320 - JOG_TAM
.eqv JOG_VEL          2                # pixels por quadro
.eqv FORCA_PULO       -9
.eqv GRAVIDADE        1

# ------------------------- ETAPA 1: cronômetro ----------------------------
.eqv TEMPO_FASE       5400             # 90 s x 60 quadros

# ------------------------- ETAPAS 2 e 4: chefão ---------------------------
.eqv CH_INATIVO       0                # ainda não apareceu
.eqv CH_ENTRADA       1                # descendo do alto
.eqv CH_LUTA          2                # andando e atacando
.eqv CH_ABRINDO       3                # treme antes de perguntar
.eqv CH_GOLPE         4                # levou um acerto (pisca)
.eqv CH_MORRENDO      5                # derrotado: pisca e cai

.eqv CHEFE_Y          40               # altura onde ele voa
.eqv CHEFE_ATAQUE_MIN 24               # nunca ataca mais rápido que isto (quadros)
.eqv NUM_CHEFES       3

# campos do registro de um chefão (deslocamentos em bytes, como um struct)
.eqv CB_TAM           0                # lado do quadrado
.eqv CB_VIDA          4                # acertos para vencer
.eqv CB_PRIMEIRA      8                # quadros até a 1ª pergunta
.eqv CB_INTERVALO     12               # quadros entre as perguntas seguintes
.eqv CB_ATAQUE        16               # quadros entre ataques (vida cheia)
.eqv CB_RAIVA         20               # quanto o ataque acelera por vida perdida
.eqv CB_TIROS         24               # projéteis por ataque
.eqv CB_ABERTURA      28               # velocidade de lado do leque (1/16 px)
.eqv CB_VEL           32               # pixels por quadro andando
.eqv CB_PROJ          36               # estilo do projétil: 0 = cheio, 1 = vazado
.eqv CB_PROJ2         40               # estilo alternativo (alterna com o outro)

# ------------------------- ETAPA 3: projéteis -----------------------------
.eqv MAX_PROJ         12
.eqv TAM_PROJ         32               # bytes de cada projétil no vetor
.eqv PROJ_LADO        8                # o projétil é um quadrado 8 x 8
.eqv P_X              0                # campos de um projétil
.eqv P_Y              4
.eqv P_VY             8                # 1/16 px por quadro
.eqv P_RESTO_Y        12               # fração de pixel guardada (0..15)
.eqv P_ATIVO          16
.eqv P_VX             20               # 1/16 px por quadro
.eqv P_RESTO_X        24
.eqv P_ESTILO         28
.eqv PROJ_VY0         8                # velocidade inicial de queda (1/16 px)
.eqv PROJ_GRAV        3                # gravidade (1/16 px por quadro)
.eqv PROJ_VY_MAX      56

# ------------------------- ETAPA 5: filminho ------------------------------
.eqv CENA_PULA        1
.eqv CENA_ANDA        2
.eqv CENA_GIRA        3

.eqv DEPOIS_VOLTA     0                # no fim volta para o jogo
.eqv DEPOIS_REINICIA  1                # no fim recomeça a fase

# linha do tempo (quadros)
.eqv CIN_ABRE         16               # 0..16: a faixa de cinema abre
.eqv CIN_CLARAO       160              # 16..160: a cena; 160: clarão
.eqv CIN_FECHA        166              # 166..180: a faixa fecha
.eqv CIN_FIM          180
.eqv CIN_PULA_ENTER   30               # ENTER só pula depois de meio segundo

.eqv CIN_MEIO         104              # centro da faixa (y): ela vai de 40 a 168
.eqv CIN_MEIA_ALT     64               # meia altura da faixa aberta
.eqv CIN_VEL_FAIXA    5                # pixels por quadro abrindo/fechando
.eqv CIN_PALCO        152              # "chão" das cenas
.eqv CIN_ATOR         24               # o ator é um quadrado 24 x 24
.eqv CIN_ATOR_Y       128              # CIN_PALCO - CIN_ATOR
.eqv CIN_PULO         -11              # força do pulo da cena 1
.eqv CIN_VEL_ANDA     38               # cena 2: 38/16 = 2,375 px por quadro
.eqv CIN_GIRA_MEIO    16               # cena 3: meio lado do quadrado (32 x 32)
