# Troca de fases: carregar, trocar pelas teclas 1 e 2, chegada na bandeira.

.text
# carregar_fase: a0 = registro da fase.  Troca o mapa, reposiciona e toca a nota
carregar_fase:
    la t0, fase_atual
    sw a0, 0(t0)
    lw t1, F_MAPA(a0)
    la t0, mapa_atual
    sw t1, 0(t0)
    lw t1, F_INICIO_X(a0)
    la t0, jogador_x
    sw t1, 0(t0)
    la t0, camera_x
    sw zero, 0(t0)
    # som: nota da fase, duração 600 ms, instrumento 80, volume 100
    lw a0, F_NOTA(a0)
    li a1, 600
    li a2, 80
    li a3, 100
    li a7, 31
    ecall
    ret

# ler_troca_de_fase: tecla 1 vai para a fase 1, tecla 2 para a fase 2
ler_troca_de_fase:
    addi sp, sp, -4
    sw ra, 0(sp)

    li a0, SC_1
    call tecla_pressionada
    beqz a0, ltf_tecla2
    la a0, fase_1
    la t0, fase_atual
    lw t0, 0(t0)
    beq a0, t0, ltf_fim              # já está nela: não recarrega
    call carregar_fase
    j ltf_fim

    ltf_tecla2: # tecla 2
        li a0, SC_2
        call tecla_pressionada
        beqz a0, ltf_fim
        la a0, fase_2
        la t0, fase_atual
        lw t0, 0(t0)
        beq a0, t0, ltf_fim
        call carregar_fase

    ltf_fim: # restaura o ra
        lw ra, 0(sp)
        addi sp, sp, 4
        ret

# verificar_meta: chegou na bandeira? carrega a próxima fase
verificar_meta:
    addi sp, sp, -4
    sw ra, 0(sp)
    la t0, mapa_atual
    lw t0, 0(t0)
    lw t0, 0(t0)
    slli t0, t0, 4
    addi t0, t0, -32                 # bandeira a 2 blocos do fim do mapa
    la t1, jogador_x
    lw t1, 0(t1)
    blt t1, t0, vm_fim
    la t0, fase_atual
    lw t0, 0(t0)
    lw a0, F_PROXIMA(t0)
    beqz a0, vm_zerou
    call carregar_fase
    j vm_fim

vm_zerou: # sem próxima fase: fim do jogo
    li a7, 10
    ecall

vm_fim: # restaura o ra
    lw ra, 0(sp)
    addi sp, sp, 4
    ret

# desenhar_meta: a0 = frame.  Poste e bandeira no fim do mapa
desenhar_meta:
    addi sp, sp, -12
    sw ra, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    mv s1, a0
    la t0, mapa_atual
    lw t0, 0(t0)
    lw t0, 0(t0)
    slli t0, t0, 4
    addi t0, t0, -32
    la t1, camera_x
    lw t1, 0(t1)
    sub s2, t0, t1                   # s2 = x da bandeira na tela

    mv a0, s2                        # poste
    li a1, 144
    li a2, 4
    li a3, 64
    li a4, COR_POSTE
    mv a5, s1
    call preencher_retangulo

    addi a0, s2, 4                   # bandeira
    li a1, 144
    li a2, 16
    li a3, 12
    li a4, COR_BANDEIRA
    mv a5, s1
    call preencher_retangulo

    lw ra, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    addi sp, sp, 12
    ret
