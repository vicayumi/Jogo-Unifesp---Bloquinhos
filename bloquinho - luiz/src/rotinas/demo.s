############################################################################
#  DEMO: MUNDO DE BLOCOS, JOGADOR, CÂMERA E PAINEL DO MOTOR
#
#  No jogo completo, o jogador, a física, os monstros e o cenário são das
#  outras partes do grupo. Aqui eles foram trocados por coisas simples, só
#  para o motor (que é a minha parte) ter algo para mostrar:
#    - o jogador é um retângulo vermelho que anda no chão e dá um pulinho
#    - o cenário é feito de blocos: céu, nuvens, prédios, arbustos, chão
#    - o painel do motor (tecla H) mostra as variáveis do motor ao vivo
#
#  atualizar_camera e redesenhar_fundo seguem o mesmo jeito do jogo original:
#  o fundo só é redesenhado quando a câmera ou as nuvens mexem.
############################################################################

.eqv COR_CINZA_ESCURO 0x52             # cinza escuro (tecla solta no painel)

.eqv PAINEL_X   6                      # x da caixa do painel do motor
.eqv PAINEL_Y   18                     # y da caixa (abaixo do "ESTADO n" do canto)
.eqv PAINEL_L   308                    # largura da caixa (quase a tela toda)
.eqv PAINEL_A   112                    # altura da caixa (acaba em y = 130)
.eqv PAINEL_TX  14                     # x da coluna da esquerda do painel
.eqv PAINEL_TX2 186                    # x da coluna da direita (teclado)

.data                                  # área de dados
.align 2                               # alinho em 4 bytes
texto_numero:   .space 12              # onde escrever_numero monta o número em texto
texto_binario:  .space 36              # onde escrever_binario monta os bits em texto

# as 4 "luzes" do painel: o bit de cada tecla, onde fica (x, y) e o nome
bits_luzes:     .word T_ESQ, T_DIR, T_PULO, T_ENTER       # bit de cada luz
x_luzes:        .word 186, 236, 186, 236                  # x de cada luz no painel
y_luzes:        .word 74, 74, 86, 86                      # y de cada luz (2 linhas de 2)
nomes_luzes:    .word txt_l_esq, txt_l_dir, txt_l_pulo, txt_l_enter   # nome de cada luz

# nuvens: x, y  (o x vai de 0 a NUVEM_VOLTA; termina com -1)
nuvens:
.word 10, 20,   100, 40,   180, 14,   270, 36,   360, 22,   430, 46   # 6 nuvens
.word -1                               # fim da lista

.text                                  # área de código

# --------------------------------------------------------------------------
# carregar_demo: deixa tudo pronto para começar (parecido com o carregar_fase do original)
# --------------------------------------------------------------------------
carregar_demo:
    la   t0, jogador_x                 # t0 = endereço do x do jogador
    li   t1, JOGADOR_X_INICIAL         # t1 = x do começo
    sw   t1, 0(t0)                     # o jogador começa no x inicial
    la   t0, jogador_y                 # t0 = endereço do y do jogador
    li   t1, JOGADOR_Y_CHAO            # t1 = y em pé no chão
    sw   t1, 0(t0)                     # o jogador começa no chão
    la   t0, jogador_espelhar          # t0 = endereço do espelhar
    sw   zero, 0(t0)                   # olhando para a direita
    la   t0, jogador_pulo              # t0 = endereço do pulo
    sw   zero, 0(t0)                   # não está pulando
    la   t0, jogador_desloc_y          # t0 = endereço do deslocamento
    sw   zero, 0(t0)                   # sem deslocamento
    la   t0, mapa_atual                # t0 = endereço do mapa atual
    la   t1, mapa_mundo                # t1 = o mapa de blocos da demo
    sw   t1, 0(t0)                     # mapa_atual = mapa_mundo
    la   t0, camera_x                  # t0 = endereço da câmera
    sw   zero, 0(t0)                   # câmera no começo do mundo
    la   t0, camera_ultimo             # t0 = endereço de camera_ultimo
    li   t1, 99999                     # 99999 nunca é igual à câmera...
    sw   t1, 0(t0)                     # ...então o fundo vai ser redesenhado
    la   t0, modo_buffer               # t0 = endereço do modo do buffer
    li   t1, 1                         # t1 = 1
    sw   t1, 0(t0)                     # double buffering volta a ficar ligado
    la   t0, espera_ms                 # t0 = endereço da duração do quadro
    li   t1, MS_POR_QUADRO             # t1 = 16 ms
    sw   t1, 0(t0)                     # velocidade normal
    la   t0, luzes_nova                # t0 = endereço das luzes
    sw   zero, 0(t0)                   # apago a luz 0
    sw   zero, 4(t0)                   # apago a luz 1
    sw   zero, 8(t0)                   # apago a luz 2
    sw   zero, 12(t0)                  # apago a luz 3
    ret                                # volto


# --------------------------------------------------------------------------
# atualizar_demo: um quadro do "jogador" da demo (chamada por estado_jogando)
#   - teclas que ligam/desligam coisas do motor (H, B, L)
#   - teclas que trocam de estado (N, C, 4, 8, 9)
#   - luzes de "tecla nova" do painel
#   - andar e pular
# --------------------------------------------------------------------------
atualizar_demo:
    addi sp, sp, -16                   # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2
    sw   s3, 12(sp)                    # guardo s3

    # ---- H: mostra / esconde o painel ----
    li   a0, T_PAINEL                  # a0 = bit do H
    call tecla_nova                    # acabou de apertar H?
    beqz a0, ad_buffer                 # não: pulo
    la   t0, painel_ligado             # sim: t0 = endereço de painel_ligado
    lw   t1, 0(t0)                     # t1 = 0 ou 1
    xori t1, t1, 1                     # inverto
    sw   t1, 0(t0)                     # guardo
ad_buffer:
    # ---- B: liga / desliga o double buffering ----
    li   a0, T_BUFFER                  # a0 = bit do B
    call tecla_nova                    # acabou de apertar B?
    beqz a0, ad_lento                  # não: pulo
    la   t0, modo_buffer               # sim: t0 = endereço de modo_buffer
    lw   t1, 0(t0)                     # t1 = 0 ou 1
    xori t1, t1, 1                     # inverto
    sw   t1, 0(t0)                     # guardo
ad_lento:
    # ---- L: câmera lenta (cada quadro passa a durar 250 ms) ----
    li   a0, T_LENTO                   # a0 = bit do L
    call tecla_nova                    # acabou de apertar L?
    beqz a0, ad_morrer                 # não: pulo
    la   t0, espera_ms                 # sim: t0 = endereço de espera_ms
    lw   t1, 0(t0)                     # t1 = duração atual do quadro
    li   t2, MS_POR_QUADRO             # t2 = 16 (normal)
    li   t3, MS_CAMERA_LENTA           # t3 = 250 (lento)
    beq  t1, t2, ad_lento_liga         # se está normal, vou deixar lento
    sw   t2, 0(t0)                     # está lento: volto ao normal
    j    ad_morrer                     # continuo
ad_lento_liga:
    sw   t3, 0(t0)                     # deixo lento
ad_morrer:
    # ---- N, C, 4, 8, 9: trocam de estado ----
    li   a0, T_MORRER                  # a0 = bit do N
    call tecla_nova                    # acabou de apertar N?
    beqz a0, ad_concluir               # não: pulo
    la   t0, jogador_pulo              # sim: paro o pulinho (a morte cuida do movimento)
    sw   zero, 0(t0)                   # pulo = 0
    li   a0, ESTADO_MORTE              # próximo estado: morte
    j    ad_troca                      # vou trocar
ad_concluir:
    li   a0, T_CONCLUIR                # a0 = bit do C
    call tecla_nova                    # acabou de apertar C?
    beqz a0, ad_ex4                    # não: pulo
    li   a0, ESTADO_CONCLUIDA          # próximo estado: concluída
    j    ad_troca                      # vou trocar
ad_ex4:
    li   a0, T_EX4                     # a0 = bit do 4
    call tecla_nova                    # acabou de apertar 4?
    beqz a0, ad_ex8                    # não: pulo
    li   a0, ESTADO_PERGUNTA           # próximo estado: 4
    j    ad_troca                      # vou trocar
ad_ex8:
    li   a0, T_EX8                     # a0 = bit do 8
    call tecla_nova                    # acabou de apertar 8?
    beqz a0, ad_ex9                    # não: pulo
    li   a0, ESTADO_PORTA              # próximo estado: 8
    j    ad_troca                      # vou trocar
ad_ex9:
    li   a0, T_EX9                     # a0 = bit do 9
    call tecla_nova                    # acabou de apertar 9?
    beqz a0, ad_luzes                  # não: nenhuma troca, sigo para as luzes
    li   a0, ESTADO_CINEMA             # próximo estado: 9
ad_troca:
    call mudar_estado                  # troco de estado (no próximo quadro o laço chama a tela nova)
    j    ad_fim                        # neste quadro não mexo mais no jogador

ad_luzes:
    # ---- luzes do painel: acendem quando a tecla é NOVA e apagam sozinhas ----
    la   s1, luzes_nova                # s1 = endereço da luz 0
    la   s2, bits_luzes                # s2 = endereço do bit da luz 0
    li   s3, 4                         # s3 = 4 luzes para tratar
ad_luz:
    lw   a0, 0(s2)                     # a0 = bit da tecla desta luz
    call tecla_nova                    # essa tecla acabou de ser apertada?
    beqz a0, ad_luz_apaga              # não: vou deixar a luz apagando
    li   t1, LUZ_QUADROS               # sim: t1 = 20 quadros
    sw   t1, 0(s1)                     # a luz acende por 20 quadros
    j    ad_luz_prox                   # próxima luz
ad_luz_apaga:
    lw   t1, 0(s1)                     # t1 = quanto falta para a luz apagar
    beqz t1, ad_luz_prox               # já está apagada: nada a fazer
    addi t1, t1, -1                    # falta um quadro a menos
    sw   t1, 0(s1)                     # guardo
ad_luz_prox:
    addi s1, s1, 4                     # próxima luz
    addi s2, s2, 4                     # próximo bit
    addi s3, s3, -1                    # falta uma luz a menos
    bnez s3, ad_luz                    # se ainda falta, repito

    # ---- andar (tecla SEGURADA: anda enquanto estiver apertada) ----
    li   a0, T_ESQ                     # a0 = bit da esquerda
    call tecla_segurada                # a esquerda está segurada?
    beqz a0, ad_direita                # não: pulo
    la   t0, jogador_x                 # sim: t0 = endereço do x
    lw   t1, 0(t0)                     # t1 = x
    li   t2, VEL_ANDAR                 # t2 = 3 pixels
    sub  t1, t1, t2                    # ando para a esquerda (x - 3)
    sw   t1, 0(t0)                     # guardo
    la   t0, jogador_espelhar          # t0 = endereço do espelhar
    li   t1, 1                         # t1 = 1
    sw   t1, 0(t0)                     # olhando para a esquerda
ad_direita:
    li   a0, T_DIR                     # a0 = bit da direita
    call tecla_segurada                # a direita está segurada?
    beqz a0, ad_limites                # não: pulo
    la   t0, jogador_x                 # sim: t0 = endereço do x
    lw   t1, 0(t0)                     # t1 = x
    addi t1, t1, VEL_ANDAR             # ando para a direita
    sw   t1, 0(t0)                     # guardo
    la   t0, jogador_espelhar          # t0 = endereço do espelhar
    sw   zero, 0(t0)                   # olhando para a direita
ad_limites:
    la   t0, jogador_x                 # t0 = endereço do x
    lw   t1, 0(t0)                     # t1 = x
    bgez t1, ad_lim_dir                # se não é negativo, está bom na esquerda
    li   t1, 0                         # senão, prendo no 0
ad_lim_dir:
    la   t2, mapa_atual                # t2 = endereço do mapa atual
    lw   t2, 0(t2)                     # t2 = mapa
    lw   t2, 0(t2)                     # t2 = colunas do mapa
    slli t2, t2, 4                     # t2 = largura do mundo em pixels (colunas * 16)
    addi t2, t2, -12                   # t2 = maior x (largura - largura do jogador)
    ble  t1, t2, ad_lim_ok             # se não passou, está bom
    mv   t1, t2                        # senão, prendo no maior x
ad_lim_ok:
    sw   t1, 0(t0)                     # guardo o x corrigido

    # ---- pulinho (tecla NOVA: segurar não fica pulando) ----
    la   t0, jogador_pulo              # t0 = endereço do pulo
    lw   t1, 0(t0)                     # t1 = quadro do pulo (0 = no chão)
    bnez t1, ad_pulando                # se já está pulando, continuo o pulo
    li   a0, T_PULO                    # a0 = bit do pulo
    call tecla_nova                    # acabou de apertar pulo?
    beqz a0, ad_fim                    # não: terminei
    li   t1, 1                         # sim: começo o pulo no quadro 1
ad_pulando:
    li   t2, PULO_QUADROS              # t2 = 24
    sub  t3, t1, t2                    # t3 = t - 24 (negativo durante o pulo)
    mul  t3, t3, t1                    # t3 = t * (t - 24): uma parábola (sobe e desce)
    srai t3, t3, 2                     # divido por 4 (no meio do pulo fica -36 pixels)
    la   t0, jogador_desloc_y          # t0 = endereço do deslocamento
    sw   t3, 0(t0)                     # guardo
    addi t1, t1, 1                     # próximo quadro do pulo
    ble  t1, t2, ad_pulo_guarda        # se ainda não acabou, guardo
    li   t1, 0                         # acabou: volta para o chão
    sw   zero, 0(t0)                   # deslocamento 0
ad_pulo_guarda:
    la   t0, jogador_pulo              # t0 = endereço do pulo
    sw   t1, 0(t0)                     # guardo o quadro do pulo
ad_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    lw   s3, 12(sp)                    # devolvo s3
    addi sp, sp, 16                    # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# atualizar_camera: centraliza a câmera no jogador (sem sair do mapa).
#   Se a câmera ou as nuvens mudaram, redesenha o cenário no buffer 'fundo'.
#   (igual ao original, só sem a parte da arena do chefão)
# --------------------------------------------------------------------------
atualizar_camera:
    addi sp, sp, -4                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    la   t0, jogador_x                 # t0 = endereço do x do jogador
    lw   t1, 0(t0)                     # t1 = x do jogador
    addi t1, t1, -154                  # t1 = x - 160 + 6: jogador no centro da tela
    la   t0, mapa_atual                # t0 = endereço do mapa atual
    lw   t0, 0(t0)                     # t0 = mapa
    lw   t2, 0(t0)                     # t2 = largura do mapa em blocos
    slli t2, t2, 4                     # ... em pixels
    li   t3, LARGURA_TELA              # t3 = 320
    sub  t2, t2, t3                    # t2 = maior valor possível da câmera
    ble  t1, t2, ac_max_ok             # se não passou do máximo, ok
    mv   t1, t2                        # senão, prendo no máximo
ac_max_ok:
    bgez t1, ac_guarda                 # se não é negativo, ok
    li   t1, 0                         # senão, prendo no 0
ac_guarda:
    la   t0, camera_x                  # t0 = endereço da câmera
    sw   t1, 0(t0)                     # guardo a câmera
    la   t0, camera_ultimo             # t0 = endereço de camera_ultimo
    lw   t2, 0(t0)                     # t2 = câmera do último desenho do fundo
    la   t3, nuvem_x                   # t3 = endereço de nuvem_x
    lw   t4, 0(t3)                     # t4 = nuvem agora
    la   t5, nuvem_ultimo              # t5 = endereço de nuvem_ultimo
    lw   t6, 0(t5)                     # t6 = nuvem do último desenho do fundo
    bne  t1, t2, ac_refaz              # a câmera mexeu: refaço o fundo
    beq  t4, t6, ac_fim                # nem câmera nem nuvens mexeram: não faço nada
ac_refaz:
    sw   t1, 0(t0)                     # guardo a câmera deste desenho
    sw   t4, 0(t5)                     # guardo a nuvem deste desenho
    call redesenhar_fundo              # redesenho o fundo
ac_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    addi sp, sp, 4                     # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# redesenhar_fundo: monta o cenário no buffer 'fundo', de trás para frente
#   (algoritmo do pintor: o que é desenhado depois fica por cima)
#     1) céu de uma cor só
#     2) nuvens   - andam com 1/4 da câmera + o vento (nuvem_x)
#     3) prédios  - andam com 1/2 da câmera (parallax: parecem mais longe)
#     4) blocos   - arbustos, plataformas e chão, andam junto com a câmera
# --------------------------------------------------------------------------
redesenhar_fundo:
    addi sp, sp, -12                   # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2

    # 1) céu
    la   a0, fundo                     # a0 = buffer 'fundo'
    li   a1, COR_CEU                   # a1 = azul do céu
    call preencher_frame               # pinto o buffer inteiro (a mesma rotina das telas)

    # 2) nuvens
    la   t0, camera_x                  # t0 = endereço da câmera
    lw   t1, 0(t0)                     # t1 = câmera
    srli t1, t1, 2                     # t1 = câmera / 4 (as nuvens andam bem devagar)
    la   t0, nuvem_x                   # t0 = endereço de nuvem_x
    lw   t2, 0(t0)                     # t2 = quanto o vento já empurrou
    add  s2, t1, t2                    # s2 = quanto as nuvens andaram no total
    la   s1, nuvens                    # s1 = lista de nuvens
rf_nuvem:
    lw   t0, 0(s1)                     # t0 = x da nuvem
    bltz t0, rf_predios                # se é -1, acabaram as nuvens
    sub  t0, t0, s2                    # t0 = x - deslocamento (pode dar negativo, até -639)
    addi t0, t0, 960                   # somo 2 voltas (960): fica positivo e o resto não muda
    li   t1, NUVEM_VOLTA               # t1 = 480 (tamanho da volta)
    remu t0, t0, t1                    # t0 = resto da divisão por 480 (entre 0 e 479)
    li   t2, 400                       # t2 = 400
    blt  t0, t2, rf_n_desenha          # se está antes de 400, desenho ali
    sub  t0, t0, t1                    # senão, ponho à esquerda (aparece entrando pela esquerda)
rf_n_desenha:
    mv   a1, t0                        # a1 = x na tela
    lw   a2, 4(s1)                     # a2 = y da nuvem
    la   a0, img_nuvem                 # a0 = imagem da nuvem
    call desenhar_camada               # desenho no 'fundo' (com recorte nas bordas)
    addi s1, s1, 8                     # próxima nuvem (2 words)
    j    rf_nuvem                      # repito

    # 3) prédios (parallax)
rf_predios:
    la   t0, camera_x                  # t0 = endereço da câmera
    lw   t1, 0(t0)                     # t1 = câmera
    srli t1, t1, 1                     # t1 = câmera / 2 (andam na metade da velocidade)
    la   a0, mapa_predios              # a0 = mapa dos prédios
    srli a1, t1, 4                     # a1 = coluna na borda esquerda (/16)
    andi a2, t1, 15                    # a2 = pixels dessa coluna que já saíram (%16)
    call desenhar_mapa                 # desenho os prédios

    # 4) blocos do mundo (igual ao original: mapa_atual com a câmera)
    la   t0, camera_x                  # t0 = endereço da câmera
    lw   t1, 0(t0)                     # t1 = câmera
    la   t0, mapa_atual                # t0 = endereço do mapa atual
    lw   a0, 0(t0)                     # a0 = mapa
    srli a1, t1, 4                     # coluna do mapa na borda esquerda
    andi a2, t1, 15                    # pixels da coluna que já saíram da tela
    call desenhar_mapa                 # desenho os blocos

    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    addi sp, sp, 12                    # fecho o espaço da pilha
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_cena: tudo o que aparece durante o jogo.  a0 = frame de destino
#   (mesma ideia do original: copia o fundo pronto e desenha o resto por cima)
# --------------------------------------------------------------------------
desenhar_cena:
    addi sp, sp, -8                    # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    mv   s1, a0                        # s1 = destino
    call copiar_fundo                  # cenário + blocos (apaga o quadro anterior inteiro)
    call atraso_sem_buffer             # sem double buffering: espero um pouco (para dar para ver o problema)

    la   a0, img_jogador               # a0 = imagem do jogador
    la   t0, jogador_x                 # t0 = endereço do x
    lw   a1, 0(t0)                     # a1 = x do jogador no mundo
    la   t0, camera_x                  # t0 = endereço da câmera
    lw   t0, 0(t0)                     # t0 = câmera
    sub  a1, a1, t0                    # a1 = x na tela (mundo - câmera)
    la   t0, jogador_y                 # t0 = endereço do y
    lw   a2, 0(t0)                     # a2 = y
    la   t0, jogador_desloc_y          # t0 = endereço do deslocamento
    lw   t0, 0(t0)                     # t0 = deslocamento (pulo ou morte)
    add  a2, a2, t0                    # a2 = y na tela
    la   t0, jogador_espelhar          # t0 = endereço do espelhar
    lw   a3, 0(t0)                     # a3 = espelhar
    mv   a4, s1                        # a4 = destino
    call desenhar_imagem               # desenho o jogador

    mv   a0, s1                        # a0 = destino
    call desenhar_estado               # "ESTADO n: NOME" no canto
    la   t0, painel_ligado             # t0 = endereço de painel_ligado
    lw   t0, 0(t0)                     # t0 = 1 ligado, 0 desligado
    beqz t0, dc_dica                   # desligado: só a dica embaixo
    mv   a0, s1                        # a0 = destino
    call desenhar_painel_motor         # desenho o painel do motor
    j    dc_fim                        # terminei
dc_dica:
    la   t0, estado_jogo               # t0 = endereço do estado
    lw   t0, 0(t0)                     # t0 = estado atual
    li   t1, ESTADO_JOGANDO            # t1 = 3
    bne  t0, t1, dc_fim                # a dica só aparece jogando
    la   a0, txt_dica_jogo             # a0 = dica das teclas
    li   a1, 6                         # x = 6
    li   a2, 224                       # y = 224 (em cima do chão)
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto_sombra         # escrevo
dc_fim:
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    addi sp, sp, 8                     # fecho o espaço da pilha
    ret                                # volto

# atraso_sem_buffer: se o double buffering está desligado, espera ATRASO_SEM_BUFFER ms.
#   Assim, desenhando direto no frame visível, a tela fica um tempo só com o
#   fundo (sem o jogador e sem o painel): é o "pisca-pisca" que o double buffering evita.
atraso_sem_buffer:
    la   t0, modo_buffer               # t0 = endereço de modo_buffer
    lw   t0, 0(t0)                     # t0 = 1 ligado, 0 desligado
    bnez t0, asb_fim                   # ligado: não espero nada
    csrr t1, time                      # t1 = agora (ms)
asb_loop:
    csrr t2, time                      # t2 = agora de novo
    sub  t2, t2, t1                    # t2 = quanto já passou
    li   t3, ATRASO_SEM_BUFFER         # t3 = 6 ms
    blt  t2, t3, asb_loop              # se não deu 6 ms, continuo esperando
asb_fim:
    ret                                # volto


# --------------------------------------------------------------------------
# desenhar_painel_motor: caixa com as variáveis do motor ao vivo.  a0 = destino
#   Coluna da esquerda: variáveis do laço e do vídeo.
#   Coluna da direita: o teclado (bits e luzes).
#   A caixa acaba em y = 130, acima do ponto mais alto do pulo (y = 144).
# --------------------------------------------------------------------------
desenhar_painel_motor:
    addi sp, sp, -16                   # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2
    sw   s3, 12(sp)                    # guardo s3
    mv   s1, a0                        # s1 = destino

    li   a0, PAINEL_X                  # x da caixa
    li   a1, PAINEL_Y                  # y da caixa
    li   a2, PAINEL_L                  # largura
    li   a3, PAINEL_A                  # altura
    li   a4, COR_PAINEL                # cor de dentro
    mv   a5, s1                        # destino
    li   a6, COR_AMARELO               # borda amarela
    call desenhar_painel               # desenho a caixa

    la   a0, txt_p_titulo              # a0 = "MOTOR DO JOGO  (H esconde)"
    li   a1, PAINEL_TX                 # x da coluna da esquerda
    li   a2, 24                        # y = 24
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo o título

    # ---------------- coluna da esquerda ----------------
    la   t0, tempo                     # t0 = endereço do tempo
    lw   a0, 0(t0)                     # a0 = quadros desde o começo
    call escrever_numero               # a0 = o número em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_quadro              # a0 = "quadro (tempo): "
    li   a2, 38                        # y = 38
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   t0, estado_jogo               # t0 = endereço do estado
    lw   a0, 0(t0)                     # a0 = estado atual
    call escrever_numero               # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_estado              # a0 = "estado_jogo: "
    li   a2, 50                        # y = 50
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   t0, frame_visivel             # t0 = endereço de frame_visivel
    lw   a0, 0(t0)                     # a0 = frame que está aparecendo
    call escrever_numero               # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_frame               # a0 = "frame visível: "
    li   a2, 62                        # y = 62
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   a1, txt_ligado                # a1 = "LIGADO"
    la   t0, modo_buffer               # t0 = endereço de modo_buffer
    lw   t0, 0(t0)                     # t0 = 1 ligado, 0 desligado
    bnez t0, dpm_buffer                # ligado: fica "LIGADO"
    la   a1, txt_desligado             # desligado: a1 = "DESLIGADO"
dpm_buffer:
    la   a0, txt_p_buffer              # a0 = "double buffer (B): "
    li   a2, 74                        # y = 74
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   t0, quadro_trabalho           # t0 = endereço de quadro_trabalho
    lw   a0, 0(t0)                     # a0 = ms que o último quadro trabalhou
    call escrever_numero               # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_trabalho            # a0 = "trabalho (ms): "
    li   a2, 86                        # y = 86
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   t0, espera_ms                 # t0 = endereço de espera_ms
    lw   a0, 0(t0)                     # a0 = duração de cada quadro
    call escrever_numero               # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_duracao             # a0 = "duração (L, ms): "
    li   a2, 98                        # y = 98
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    la   t0, camera_x                  # t0 = endereço da câmera
    lw   a0, 0(t0)                     # a0 = câmera
    call escrever_numero               # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_camera              # a0 = "camera_x: "
    li   a2, 110                       # y = 110
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX                 # x da coluna da esquerda
    call linha_painel                  # escrevo a linha

    # ---------------- coluna da direita: teclado ----------------
    la   a0, txt_p_teclas              # a0 = "teclas (1 bit cada):"
    li   a1, PAINEL_TX2                # x da coluna da direita
    li   a2, 38                        # y = 38
    li   a3, COR_CINZA                 # cinza
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo

    la   t0, teclas_agora              # t0 = endereço de teclas_agora
    lw   a0, 0(t0)                     # a0 = bits das teclas seguradas
    li   a1, 13                        # 13 bits (as 13 teclas da demo)
    call escrever_binario              # a0 = os bits em texto ("0000000000101")
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_agora               # a0 = "agora: "
    li   a2, 50                        # y = 50
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX2                # x da coluna da direita
    call linha_painel                  # escrevo a linha

    la   t0, teclas_novas              # t0 = endereço de teclas_novas
    lw   a0, 0(t0)                     # a0 = bits das teclas novas (só ficam 1 quadro!)
    li   a1, 13                        # 13 bits
    call escrever_binario              # em texto
    mv   a1, a0                        # a1 = valor
    la   a0, txt_p_novas               # a0 = "novas: "
    li   a2, 62                        # y = 62
    mv   a3, s1                        # destino
    li   a4, PAINEL_TX2                # x da coluna da direita
    call linha_painel                  # escrevo a linha

    # as 4 luzes: verde = tecla nova (acende 20 quadros), amarelo = segurada, cinza = solta
    li   s2, 0                         # s2 = número da luz (0 a 3)
dpm_luz:
    slli s3, s2, 2                     # s3 = luz * 4 (posição nas tabelas)
    la   t0, luzes_nova                # t0 = tabela das luzes
    add  t0, t0, s3                    # t0 = endereço desta luz
    lw   t0, 0(t0)                     # t0 = quadros que faltam para apagar
    li   a4, COR_VERDE                 # a4 = verde
    bnez t0, dpm_luz_desenha           # luz acesa: fica verde
    la   t0, bits_luzes                # t0 = tabela de bits
    add  t0, t0, s3                    # t0 = endereço do bit desta luz
    lw   a0, 0(t0)                     # a0 = bit da tecla
    call tecla_segurada                # a tecla está segurada?
    li   a4, COR_AMARELO               # a4 = amarelo
    bnez a0, dpm_luz_desenha           # segurada: fica amarela
    li   a4, COR_CINZA_ESCURO          # solta: fica cinza escuro
dpm_luz_desenha:
    la   t0, x_luzes                   # t0 = tabela de x
    add  t0, t0, s3                    # t0 = endereço do x desta luz
    lw   a0, 0(t0)                     # a0 = x do quadradinho
    la   t0, y_luzes                   # t0 = tabela de y
    add  t0, t0, s3                    # t0 = endereço do y desta luz
    lw   a1, 0(t0)                     # a1 = y da linha desta luz
    addi a1, a1, 2                     # o quadradinho fica 2 pixels abaixo do texto
    li   a2, 9                         # largura 9
    li   a3, 9                         # altura 9
    mv   a5, s1                        # destino
    call preencher_retangulo           # desenho o quadradinho da luz
    la   t0, nomes_luzes               # t0 = tabela de nomes
    add  t0, t0, s3                    # t0 = endereço do nome desta luz
    lw   a0, 0(t0)                     # a0 = nome
    la   t0, x_luzes                   # t0 = tabela de x
    add  t0, t0, s3                    # t0 = endereço do x desta luz
    lw   a1, 0(t0)                     # a1 = x do quadradinho
    addi a1, a1, 12                    # o nome fica 12 pixels à direita
    la   t0, y_luzes                   # t0 = tabela de y
    add  t0, t0, s3                    # t0 = endereço do y desta luz
    lw   a2, 0(t0)                     # a2 = y do nome
    li   a3, COR_BRANCO                # branco
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo o nome
    addi s2, s2, 1                     # próxima luz
    li   t0, 4                         # t0 = 4 luzes
    blt  s2, t0, dpm_luz               # se ainda falta, repito

    la   a0, txt_p_legenda             # a0 = legenda das cores (2 linhas)
    li   a1, PAINEL_TX2                # x da coluna da direita
    li   a2, 100                       # y = 100
    li   a3, COR_CINZA                 # cinza
    mv   a4, s1                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo

    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    lw   s3, 12(sp)                    # devolvo s3
    addi sp, sp, 16                    # fecho o espaço da pilha
    ret                                # volto

# linha_painel: escreve "rótulo" em branco e logo depois "valor" em amarelo
#   a0 = rótulo   a1 = valor (texto)   a2 = y   a3 = destino   a4 = x
linha_painel:
    addi sp, sp, -24                   # abro espaço na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1
    sw   s2, 8(sp)                     # guardo s2
    sw   s3, 12(sp)                    # guardo s3
    sw   s4, 16(sp)                    # guardo s4
    sw   s5, 20(sp)                    # guardo s5
    mv   s1, a1                        # s1 = valor
    mv   s2, a2                        # s2 = y
    mv   s3, a3                        # s3 = destino
    mv   s4, a0                        # s4 = rótulo
    mv   s5, a4                        # s5 = x
    mv   a1, s5                        # x do rótulo
    li   a3, COR_BRANCO                # branco
    mv   a4, s3                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo o rótulo (a0 e a2 já estão certos)
    mv   a0, s4                        # a0 = rótulo
    call largura_linha                 # a0 = quantas letras tem o rótulo
    li   t0, LARG_LETRA                # t0 = 6
    mul  t0, t0, a0                    # t0 = largura do rótulo em pixels
    add  a1, t0, s5                    # a1 = x do valor (logo depois do rótulo)
    mv   a0, s1                        # a0 = valor
    mv   a2, s2                        # a2 = y
    li   a3, COR_AMARELO               # amarelo
    mv   a4, s3                        # destino
    li   a5, 1                         # escala 1
    call desenhar_texto                # escrevo o valor
    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    lw   s3, 12(sp)                    # devolvo s3
    lw   s4, 16(sp)                    # devolvo s4
    lw   s5, 20(sp)                    # devolvo s5
    addi sp, sp, 24                    # fecho o espaço da pilha
    ret                                # volto

# escrever_numero: a0 = número (0 ou mais)  ->  a0 = endereço do número em texto
#   Pego o último dígito com o resto da divisão por 10 e vou escrevendo de trás para frente.
escrever_numero:
    la   t0, texto_numero              # t0 = começo do buffer
    addi t0, t0, 11                    # t0 = última posição do buffer
    sb   zero, 0(t0)                   # o texto termina com 0
    li   t1, 10                        # t1 = 10 (base decimal)
en_loop:
    remu t2, a0, t1                    # t2 = último dígito (resto por 10)
    addi t2, t2, '0'                   # vira o caractere do dígito ('0' a '9')
    addi t0, t0, -1                    # ando uma posição para trás
    sb   t2, 0(t0)                     # escrevo o dígito
    divu a0, a0, t1                    # tiro o último dígito (divido por 10)
    bnez a0, en_loop                   # se ainda sobrou número, repito
    mv   a0, t0                        # a0 = onde o texto começa
    ret                                # volto

# escrever_binario: a0 = valor, a1 = quantos bits  ->  a0 = endereço dos bits em texto
#   (do bit mais alto para o mais baixo: o último caractere é o bit 0)
escrever_binario:
    la   t0, texto_binario             # t0 = começo do buffer
    mv   t3, t0                        # t3 = guardo o começo
eb_loop:
    addi a1, a1, -1                    # a1 = número do bit que vou escrever
    srl  t1, a0, a1                    # empurro esse bit para a posição 0
    andi t1, t1, 1                     # fico só com ele
    addi t1, t1, '0'                   # vira '0' ou '1'
    sb   t1, 0(t0)                     # escrevo
    addi t0, t0, 1                     # próxima posição
    bnez a1, eb_loop                   # se ainda falta bit, repito
    sb   zero, 0(t0)                   # o texto termina com 0
    mv   a0, t3                        # a0 = começo do texto
    ret                                # volto
