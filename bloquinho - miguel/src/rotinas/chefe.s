############################################################################
#  ETAPAS 2 e 4 - O CHEFÃO  (no jogo real: rotinas/chefes.s)
#
#  GUIADO POR DADOS: os 3 chefões usam exatamente o MESMO código. O que muda
#  entre eles é um registro (struct) de 11 words: chefe_1, chefe_2, chefe_3.
#  O código só lê os campos com  lw tX, CB_CAMPO(registro).
#  Quer um chefão mais difícil? Mude os números. Quer um 4º? Copie um
#  registro, mude os números e ponha o nome dele na tabela_chefes.
#
#  MÁQUINA DE ESTADOS (chefe_estado):
#
#     INATIVO --(estudante passa de ARENA_X)--> ENTRADA (desce do alto)
#     ENTRADA --(chegou em CHEFE_Y)----------> LUTA
#     LUTA    --(chefe_ataque zerou)---------> ataca e continua em LUTA
#     LUTA    --(chefe_pergunta zerou)-------> ABRINDO (treme 50 quadros)
#     ABRINDO --(timer zerou)----------------> abre a pergunta (ESTADO_PERGUNTA)
#     pergunta: acertou ----------------------> GOLPE (pisca 60 quadros) -> LUTA
#               errou ------------------------> LUTA (estudante "leva dano")
#               acertou a última vida --------> MORRENDO + filminho de vitória
#     MORRENDO --(150 quadros)----------------> próxima fase / próximo chefão
#
#  Cada estado só faz UM quadro de trabalho e volta: quem repete é o laço
#  do jogo. Por isso tudo é contado com timers (quadros).
############################################################################

.data
.align 2
chefe_fase:       .word 1              # qual chefão vem nesta fase (1, 2 ou 3)
                                       #   (no jogo: campo F_CHEFE do registro da fase)
chefe_estado:     .word CH_INATIVO
chefe_dados:      .word 0              # endereço do registro do chefão atual
chefe_x:          .word 0              # canto de cima à esquerda
chefe_y:          .word 0
chefe_dir:        .word 1              # 1 = direita, -1 = esquerda
chefe_vida:       .word 0
chefe_timer:      .word 0              # uso geral de cada estado
chefe_ataque:     .word 0              # quadros até o próximo ataque
chefe_pergunta:   .word 0              # quadros até a próxima pergunta
chefe_ataques:    .word 0              # quantos ataques já fez (alterna os estilos)

# registro de cada chefão, na ordem dos números (0 = nenhum)
tabela_chefes:    .word 0, chefe_1, chefe_2, chefe_3

# ---------------- chefão 1: o mais fácil (no jogo: Livro do Stewart) -------
chefe_1:
.word 32                               # CB_TAM: quadrado 32 x 32
.word 3                                # CB_VIDA
.word 300, 480                         # 1ª pergunta em 5 s; depois a cada 8 s
.word 80, 18                           # ataque a cada 80 quadros; -18 por vida perdida
.word 1, 0                             # 1 projétil, caindo reto
.word 1                                # anda 1 px por quadro
.word 0, 0                             # projéteis cheios

# ---------------- chefão 2 (no jogo: O Grafo) ------------------------------
chefe_2:
.word 40                               # quadrado 40 x 40
.word 4
.word 300, 420                         # depois a cada 7 s
.word 72, 10
.word 2, 7                             # 2 projéteis em leque
.word 1
.word 1, 1                             # projéteis vazados

# ---------------- chefão 3: o final (no jogo: Professor de AOC) ------------
chefe_3:
.word 48                               # quadrado 48 x 48
.word 5
.word 300, 390                         # depois a cada 6,5 s
.word 64, 8
.word 3, 6                             # 3 projéteis em leque
.word 2                                # anda 2 px por quadro
.word 0, 1                             # alterna cheio e vazado (os "bits 1 e 0")

.text

# ---------------------------------------------------------------------------
# chefe_reiniciar: some com o chefão e os projéteis (ao começar a fase)
# ---------------------------------------------------------------------------
chefe_reiniciar:
    la   t0, chefe_estado
    sw   zero, 0(t0)
    j    limpar_projeteis              # (tail)

# chefe_campo: a0 = campo (CB_*)  ->  a0 = valor desse campo do chefão atual
chefe_campo:
    la   t0, chefe_dados
    lw   t0, 0(t0)
    add  t0, t0, a0
    lw   a0, 0(t0)
    ret


# ---------------------------------------------------------------------------
# chefe_iniciar: o estudante entrou na arena; o chefão da fase aparece
# ---------------------------------------------------------------------------
chefe_iniciar:
    la   t0, chefe_fase                # número do chefão -> endereço do registro
    lw   t0, 0(t0)
    slli t0, t0, 2                     # x 4: cada endereço na tabela é uma word
    la   t1, tabela_chefes
    add  t1, t1, t0
    lw   t1, 0(t1)                     # t1 = registro (chefe_1, chefe_2...)
    la   t0, chefe_dados
    sw   t1, 0(t0)

    lw   t2, CB_VIDA(t1)               # vida cheia
    la   t0, chefe_vida
    sw   t2, 0(t0)
    lw   t2, CB_TAM(t1)                # x = meio da tela - metade do lado
    srli t3, t2, 1
    li   t4, 160
    sub  t4, t4, t3
    la   t0, chefe_x
    sw   t4, 0(t0)
    neg  t2, t2                        # y = -lado (começa escondido em cima)
    la   t0, chefe_y
    sw   t2, 0(t0)

    la   t0, chefe_dir
    li   t1, 1
    sw   t1, 0(t0)
    la   t0, chefe_timer
    sw   zero, 0(t0)
    la   t0, chefe_ataques
    sw   zero, 0(t0)
    la   t0, chefe_estado
    li   t1, CH_ENTRADA
    sw   t1, 0(t0)
    ret


# ---------------------------------------------------------------------------
# atualizar_chefe: um quadro do chefão (só faz o trabalho do estado atual)
# ---------------------------------------------------------------------------
atualizar_chefe:
    la   t0, chefe_estado
    lw   t1, 0(t0)
    beqz t1, ac_sai                    # INATIVO: nada a fazer
    addi sp, sp, -8
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    la   t0, chefe_dados
    lw   s1, 0(t0)                     # s1 = registro do chefão (o "struct")
    li   t2, CH_ENTRADA
    beq  t1, t2, ch_entrada
    li   t2, CH_LUTA
    beq  t1, t2, ch_luta
    li   t2, CH_ABRINDO
    beq  t1, t2, ch_abrindo
    li   t2, CH_GOLPE
    beq  t1, t2, ch_golpe
    li   t2, CH_MORRENDO
    beq  t1, t2, ch_morrendo
    j    ch_fim

    # ---- ENTRADA: desce 1 px por quadro até CHEFE_Y ----
ch_entrada:
    la   t0, chefe_y
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    li   t2, CHEFE_Y
    blt  t1, t2, ch_fim
    la   t0, chefe_estado              # chegou: começa a luta
    li   t1, CH_LUTA
    sw   t1, 0(t0)
    la   t0, chefe_ataque              # 1º ataque em 1 s
    li   t1, 60
    sw   t1, 0(t0)
    la   t0, chefe_pergunta            # 1ª pergunta: vem do registro
    lw   t1, CB_PRIMEIRA(s1)
    sw   t1, 0(t0)
    j    ch_fim

    # ---- LUTA: anda, ataca, conta até a pergunta ----
ch_luta:
    la   t0, chefe_x                   # x += velocidade x direção
    lw   t1, 0(t0)
    la   t2, chefe_dir
    lw   t3, 0(t2)
    lw   t6, CB_VEL(s1)
    mul  t6, t6, t3
    add  t1, t1, t6
    li   t5, 8                         # limite da esquerda
    bgt  t1, t5, ch_lim_dir
    mv   t1, t5
    li   t3, 1                         # bateu: vira para a direita
    sw   t3, 0(t2)
ch_lim_dir:
    lw   t5, CB_TAM(s1)                # limite da direita: 312 - lado
    li   t4, 312
    sub  t5, t4, t5
    blt  t1, t5, ch_x_ok
    mv   t1, t5
    li   t3, -1                        # bateu: vira para a esquerda
    sw   t3, 0(t2)
ch_x_ok:
    sw   t1, 0(t0)

    la   t0, chefe_ataque              # hora de atacar?
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    bgtz t1, ch_pergunta
    # próximo ataque = CB_ATAQUE - vidas_perdidas x CB_RAIVA  (mínimo 24)
    lw   t2, CB_VIDA(s1)
    la   t3, chefe_vida
    lw   t3, 0(t3)
    sub  t2, t2, t3                    # t2 = vidas perdidas
    lw   t3, CB_RAIVA(s1)
    mul  t2, t2, t3
    lw   t1, CB_ATAQUE(s1)
    sub  t1, t1, t2
    li   t2, CHEFE_ATAQUE_MIN
    bge  t1, t2, ch_ataque_ok
    mv   t1, t2
ch_ataque_ok:
    sw   t1, 0(t0)
    call chefe_atacar                  # projeteis.s

ch_pergunta:
    la   t0, chefe_pergunta            # hora da pergunta?
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    bgtz t1, ch_fim
    la   t0, chefe_estado
    li   t1, CH_ABRINDO
    sw   t1, 0(t0)
    la   t0, chefe_timer
    li   t1, 50
    sw   t1, 0(t0)
    call limpar_projeteis              # nada cai enquanto ele pergunta
    j    ch_fim

    # ---- ABRINDO: treme e depois abre a pergunta ----
ch_abrindo:
    la   t0, chefe_timer
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    bgtz t1, ch_fim
    call iniciar_pergunta              # emprestado.s (no jogo: Pessoa 4)
    j    ch_fim                        #   a resposta volta em chefe_resposta

    # ---- GOLPE: pisca e volta a lutar ----
ch_golpe:
    la   t0, chefe_timer
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    bgtz t1, ch_fim
    j    ch_volta_luta

    # ---- MORRENDO: pisca parado, depois cai, depois a fase acaba ----
ch_morrendo:
    la   t0, chefe_timer
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)
    li   t2, 150
    bge  t1, t2, ch_venceu
    li   t2, 60
    blt  t1, t2, ch_fim
    la   t0, chefe_y                   # do quadro 60 em diante: cai 2 px por quadro
    lw   t1, 0(t0)
    addi t1, t1, 2
    sw   t1, 0(t0)
    j    ch_fim
ch_venceu:
    la   t0, chefe_estado
    sw   zero, 0(t0)
    call concluir_fase                 # emprestado.s: próximo chefão
    j    ch_fim

ch_volta_luta:
    la   t0, chefe_estado
    li   t1, CH_LUTA
    sw   t1, 0(t0)
    la   t0, chefe_pergunta
    lw   t1, CB_INTERVALO(s1)
    sw   t1, 0(t0)
    la   t0, chefe_ataque
    li   t1, 60
    sw   t1, 0(t0)
ch_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    addi sp, sp, 8
ac_sai:
    ret


# ---------------------------------------------------------------------------
# chefe_resposta: chamada quando a pergunta fecha
#   a0 = 1 se o estudante acertou, 0 se errou
# ---------------------------------------------------------------------------
chefe_resposta:
    addi sp, sp, -4
    sw   ra, 0(sp)
    beqz a0, cr_errou
    la   t0, chefe_vida                # acertou: o chefão perde uma vida
    lw   t1, 0(t0)
    addi t1, t1, -1
    sw   t1, 0(t0)
    la   t2, chefe_timer
    blez t1, cr_derrotado
    li   t3, 60                        # ainda tem vida: pisca 60 quadros
    sw   t3, 0(t2)
    la   t0, chefe_estado
    li   t3, CH_GOLPE
    sw   t3, 0(t0)
    j    cr_fim
cr_derrotado:
    sw   zero, 0(t0)                   # (a vida não fica negativa)
    sw   zero, 0(t2)
    la   t0, chefe_estado
    li   t3, CH_MORRENDO
    sw   t3, 0(t0)
    call limpar_projeteis
    li   a0, CENA_PULA                 # golpe final: filminho de vitória
    li   a1, DEPOIS_VOLTA              #   (depois dele, o chefão cai)
    call iniciar_cinema
    j    cr_fim
cr_errou:
    li   a0, 0                         # errou: o estudante "leva dano"
    call dano_jogador                  #   (no jogo: Pessoa 2)
    la   t0, chefe_estado
    li   t1, CH_LUTA
    sw   t1, 0(t0)
    li   a0, CB_INTERVALO              # próxima pergunta: campo do registro
    call chefe_campo
    la   t0, chefe_pergunta
    sw   a0, 0(t0)
    la   t0, chefe_ataque
    li   t1, 60
    sw   t1, 0(t0)
cr_fim:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret


# ---------------------------------------------------------------------------
# desenhar_chefe: a0 = frame
#   LUTA/ENTRADA: quadrado cheio   ABRINDO: vazado ("aberto") e tremendo
#   GOLPE e MORRENDO: pisca (some 4 quadros, aparece 4)
# ---------------------------------------------------------------------------
desenhar_chefe:
    la   t0, chefe_estado
    lw   t1, 0(t0)
    beqz t1, dc_sai
    mv   a4, a0                        # a4 = frame
    la   t0, chefe_dados
    lw   t2, 0(t0)
    lw   a2, CB_TAM(t2)                # a2 = lado
    la   t0, chefe_x
    lw   a0, 0(t0)
    la   t0, chefe_y
    lw   a1, 0(t0)
    li   a3, 0                         # cheio
    li   a5, BRANCO

    li   t2, CH_ABRINDO
    bne  t1, t2, dc_pisca
    li   a3, 1                         # vazado
    la   t0, tempo                     # treme: +2 / -2 a cada 2 quadros
    lw   t0, 0(t0)
    andi t0, t0, 2
    addi t0, t0, -1                    # 0 -> -1, 2 -> +1
    slli t0, t0, 1                     #       x 2
    add  a0, a0, t0
    j    desenhar_caixa                # (tail)
dc_pisca:
    li   t2, CH_GOLPE
    beq  t1, t2, dc_pisca2
    li   t2, CH_MORRENDO
    bne  t1, t2, dc_desenha
dc_pisca2:
    la   t0, chefe_timer
    lw   t0, 0(t0)
    andi t0, t0, 4
    bnez t0, dc_sai                    # metade dos quadros: não desenha
dc_desenha:
    j    desenhar_caixa                # (tail)
dc_sai:
    ret


# ---------------------------------------------------------------------------
# desenhar_hud_chefe: a vida do chefão no canto de cima à direita, a0 = frame
#   quadradinho cheio = vida que falta tirar; vazado = vida já tirada
# ---------------------------------------------------------------------------
desenhar_hud_chefe:
    la   t0, chefe_estado
    lw   t0, 0(t0)
    beqz t0, dhc_sai
    addi sp, sp, -20
    sw   ra, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    mv   s1, a0                        # s1 = frame
    li   s2, 0                         # s2 = i
    la   t0, chefe_dados
    lw   t0, 0(t0)
    lw   s3, CB_VIDA(t0)               # s3 = vida total
    li   t1, 12                        # s4 = x do primeiro = 312 - 12 x total
    mul  t1, t1, s3
    li   s4, 312
    sub  s4, s4, t1
dhc_loop:
    bge  s2, s3, dhc_fim
    li   t1, 12
    mul  a0, s2, t1
    add  a0, a0, s4
    li   a1, 8
    li   a2, 8
    li   a3, 0                         # cheio se i < vida
    la   t0, chefe_vida
    lw   t0, 0(t0)
    blt  s2, t0, dhc_cor
    li   a3, 1                         # vazado
dhc_cor:
    mv   a4, s1
    li   a5, BRANCO
    call desenhar_caixa
    addi s2, s2, 1
    j    dhc_loop
dhc_fim:
    lw   ra, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    addi sp, sp, 20
dhc_sai:
    ret
