# Leitura das teclas pelo mapa de teclado do FPGRARS.

.text
# tecla_pressionada: a0 = scancode -> a0 = 1 se está apertada
tecla_pressionada:
    li   t0, MAPA_TECLAS
    srli t1, a0, 3                   # byte = scancode / 8
    add  t0, t0, t1
    lbu  t1, 0(t0)
    andi t2, a0, 7                   # bit = scancode % 8
    srl  t1, t1, t2
    andi a0, t1, 1
    ret
