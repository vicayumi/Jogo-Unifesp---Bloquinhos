# Desenho do mapa em blocos de 16 x 16, deslocado pela câmera.

.text
# desenhar_mapa: a0 = frame.  Cada '#' do mapa vira um bloco na tela
desenhar_mapa:
    addi sp,sp,-24
    sw ra, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    sw s4, 16(sp)
    sw s5, 20(sp)

    mv s1, a0                        # s1 = frame
    la t0, mapa_atual
    lw t0, 0(t0)
    lw s2, 0(t0)                     # s2 = colunas do mapa
    addi s3, t0, 8                   # s3 = primeira letra do mapa
    li s4, 0                         # s4 = linha

    dm_linha: # percorre as 15 linhas do mapa

        li t0, 15
        bge s4, t0, dm_fim
        li s5, 0                     # s5 = coluna

    dm_colunas: # percorre as colunas da linha

        bge s5, s2, dm_prox_linha
        lbu t0, 0(s3)
        li t1, '#'
        bne t0, t1, dm_prox

        # bloco: desenhar o quadrado
        slli a0, s5, 4
        la t0, camera_x
        lw t0, 0(t0)
        sub a0, a0, t0               # x no mundo - x na câmera, faz a câmera andar
        slli a1, s4, 4
        li a2, 16
        li a3, 16
        li a4, COR_BLOCO
        mv a5, s1
        call preencher_retangulo

        dm_prox: # próxima letra do mapa

            addi s3, s3, 1
            addi s5, s5, 1
            j dm_colunas

        dm_prox_linha: # próxima linha do mapa

            addi s4, s4, 1
            j dm_linha

        dm_fim: # restaura os registradores

            lw ra, 0(sp)
            lw s1, 4(sp)
            lw s2, 8(sp)
            lw s3, 12(sp)
            lw s4, 16(sp)
            lw s5, 20(sp)
            addi sp, sp, 24
            ret
