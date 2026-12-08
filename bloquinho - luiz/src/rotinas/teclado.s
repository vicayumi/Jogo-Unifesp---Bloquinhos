############################################################################
#  ROTINAS DE TECLADO  (código do jogo original)
#
#  O FPGRARS mantém um "mapa de teclas" a partir de 0xFF200520:
#  1 bit por tecla, e o número da tecla (scancode) diz onde ela está:
#     tecla com scancode N  ->  byte N / 8,  bit N % 8
#  O bit vale 1 enquanto a tecla está apertada. Dá para segurar
#  várias teclas ao mesmo tempo (andar + pular, por exemplo).
#
#  Uma vez por quadro, ler_teclado junta as teclas do jogo numa word de bits:
#     teclas_agora = teclas que estão SEGURADAS neste quadro
#     teclas_novas = teclas que ACABARAM de ser apertadas (não estavam no quadro
#                    anterior). Serve para ENTER e pulo: segurar não repete a ação.
############################################################################

.data                                  # área de dados
.align 2                               # alinho em 4 bytes
teclas_agora:     .word 0              # bits das teclas seguradas neste quadro
teclas_antes:     .word 0              # bits das teclas seguradas no quadro anterior
teclas_novas:     .word 0              # bits das teclas que acabaram de ser apertadas

# tabela: scancode, bit do jogo   (termina com 0, 0)
tabela_teclas:
.word SC_A, T_ESQ,   SC_ESQ_WIN, T_ESQ,   SC_ESQ_LINUX, T_ESQ                       # A e as setas esquerdas valem T_ESQ
.word SC_D, T_DIR,   SC_DIR_WIN, T_DIR,   SC_DIR_LINUX, T_DIR                       # D e as setas direitas valem T_DIR
.word SC_W, T_PULO,  SC_ESPACO, T_PULO,   SC_CIMA_WIN, T_PULO,   SC_CIMA_LINUX, T_PULO   # W, espaço e setas para cima valem T_PULO
.word SC_ENTER, T_ENTER,   SC_ESC, T_ESC                                            # ENTER e ESC
.word SC_B, T_BUFFER,   SC_L, T_LENTO,   SC_H, T_PAINEL                             # teclas da demo: B, L e H
.word SC_N, T_MORRER,   SC_C, T_CONCLUIR                                            # teclas da demo: N e C
.word SC_4, T_EX4,   SC_8, T_EX8,   SC_9, T_EX9                                     # teclas da demo: 4, 8 e 9
.word 0, 0                                                                          # fim da tabela

# tabela: caractere (byte), -, bit (half)   (termina com 0)
# Só ENTER e os números: letras e espaço ficam de fora porque, segurando a tecla,
# o teclado repete o caractere sozinho.
tabela_caracteres:
.byte 10, 0                            # caractere 10 (nova linha = ENTER) ...
.half T_ENTER                          # ... vale o bit T_ENTER
.byte 13, 0                            # caractere 13 (outro código do ENTER) ...
.half T_ENTER                          # ... também vale T_ENTER
.byte '4', 0                           # caractere '4' ...
.half T_EX4                            # ... vale T_EX4
.byte '8', 0                           # caractere '8' ...
.half T_EX8                            # ... vale T_EX8
.byte '9', 0                           # caractere '9' ...
.half T_EX9                            # ... vale T_EX9
.byte 0, 0                             # fim da tabela
.half 0                                # (o half do fim da tabela)
.align 2                               # volto a alinhar em 4 bytes

.text                                  # área de código

# --------------------------------------------------------------------------
# tecla_pressionada: a0 = scancode  ->  a0 = 1 se está apertada, 0 se não
# --------------------------------------------------------------------------
tecla_pressionada:
    li   t0, MAPA_TECLAS               # t0 = 0xFF200520, onde começa o mapa de teclas
    srli t1, a0, 3                     # t1 = scancode / 8 (qual byte do mapa)
    add  t0, t0, t1                    # t0 = endereço desse byte
    lbu  t1, 0(t0)                     # t1 = o byte lido (sem sinal)
    andi t2, a0, 7                     # t2 = scancode % 8 (qual bit dentro do byte)
    srl  t1, t1, t2                    # empurro o bit que eu quero para a posição 0
    andi a0, t1, 1                     # fico só com esse bit: 1 = apertada, 0 = solta
    ret                                # volto (resultado em a0)

# --------------------------------------------------------------------------
# ler_teclado: atualiza teclas_agora, teclas_novas e teclas_antes (1 vez por quadro)
# --------------------------------------------------------------------------
ler_teclado:
    addi sp, sp, -12                   # abro espaço de 12 bytes na pilha
    sw   ra, 0(sp)                     # guardo o endereço de retorno
    sw   s1, 4(sp)                     # guardo s1 (vou usar)
    sw   s2, 8(sp)                     # guardo s2 (vou usar)

    la   s1, tabela_teclas             # s1 aponta para o começo da tabela de teclas
    li   s2, 0                         # s2 = bits das teclas seguradas (começa sem nenhuma)
lt_loop:
    lw   a0, 0(s1)                     # a0 = scancode da linha atual da tabela
    beqz a0, lt_fim                    # se for 0, a tabela acabou: vou para lt_fim
    call tecla_pressionada             # pergunto se essa tecla está apertada
    beqz a0, lt_prox                   # se não está, passo para a próxima linha
    lw   t0, 4(s1)                     # t0 = bit do jogo dessa tecla
    or   s2, s2, t0                    # ligo esse bit em s2
lt_prox:
    addi s1, s1, 8                     # ando 8 bytes: próxima linha da tabela (2 words)
    j    lt_loop                       # volto a testar
lt_fim:
    la   t0, teclas_agora              # t0 = endereço de teclas_agora
    sw   s2, 0(t0)                     # guardo as teclas seguradas neste quadro
    la   t1, teclas_antes              # t1 = endereço de teclas_antes
    lw   t2, 0(t1)                     # t2 = teclas seguradas no quadro anterior
    not  t3, t2                        # t3 = o contrário de t2 (bits invertidos)
    and  t3, t3, s2                    # novas = agora E NÃO antes (só o que não estava apertado)
    sw   s2, 0(t1)                     # antes = agora (para o próximo quadro)

    # Um toque muito rápido (apertar e soltar dentro de um quadro) não aparece no
    # mapa de teclas. Mas o FPGRARS também guarda o último CARACTERE digitado em
    # 0xFF200000 (controle: bit 0 = tem caractere) e 0xFF200004 (o caractere).
    li   t0, KD_CONTROLE               # t0 = 0xFF200000
    lw   t1, 0(t0)                     # t1 = word de controle
    andi t1, t1, 1                     # fico só com o bit 0 (tem caractere esperando?)
    beqz t1, lt_guarda                 # se não tem, pulo para guardar as teclas novas
    lw   t1, 4(t0)                     # t1 = o caractere (ler também limpa o aviso)
    andi t1, t1, 255                   # fico só com 8 bits
    la   t4, tabela_caracteres         # t4 aponta para a tabela de caracteres
lt_char:
    lbu  t5, 0(t4)                     # t5 = caractere da linha atual da tabela
    beqz t5, lt_guarda                 # se for 0, a tabela acabou (caractere que o jogo não usa)
    bne  t5, t1, lt_char_prox          # se não é o caractere digitado, vou para a próxima linha
    lhu  t5, 2(t4)                     # achei: t5 = bit do jogo desse caractere
    or   t3, t3, t5                    # somo esse bit às teclas novas
    j    lt_guarda                     # terminei: vou guardar
lt_char_prox:
    addi t4, t4, 4                     # próxima linha da tabela (4 bytes)
    j    lt_char                       # volto a testar
lt_guarda:
    la   t4, teclas_novas              # t4 = endereço de teclas_novas
    sw   t3, 0(t4)                     # guardo as teclas novas deste quadro

    lw   ra, 0(sp)                     # devolvo o endereço de retorno
    lw   s1, 4(sp)                     # devolvo s1
    lw   s2, 8(sp)                     # devolvo s2
    addi sp, sp, 12                    # fecho o espaço da pilha
    ret                                # volto para quem me chamou

# a0 = bit  ->  a0 = 1 se a tecla está segurada agora
tecla_segurada:
    la   t0, teclas_agora              # t0 = endereço de teclas_agora
    lw   t0, 0(t0)                     # t0 = as teclas seguradas
    and  a0, a0, t0                    # a0 = bit pedido E teclas seguradas
    snez a0, a0                        # se deu qualquer coisa diferente de 0, a0 vira 1
    ret                                # volto (resultado em a0)

# a0 = bit  ->  a0 = 1 se a tecla acabou de ser apertada neste quadro
tecla_nova:
    la   t0, teclas_novas              # t0 = endereço de teclas_novas
    lw   t0, 0(t0)                     # t0 = as teclas novas
    and  a0, a0, t0                    # a0 = bit pedido E teclas novas
    snez a0, a0                        # se deu qualquer coisa diferente de 0, a0 vira 1
    ret                                # volto (resultado em a0)

# esquece as teclas apertadas neste quadro (ao trocar de tela, para o mesmo
# ENTER não valer duas vezes)
limpar_teclas_novas:
    la   t0, teclas_novas              # t0 = endereço de teclas_novas
    sw   zero, 0(t0)                   # zero tudo
    ret                                # volto
