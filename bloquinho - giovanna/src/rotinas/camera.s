# Câmera que segue o jogador sem mostrar nada fora do mapa.

.data
.align 2
camera_x:       .word 0              # x do mundo que aparece na borda esquerda da tela

.text
# atualizar_camera: centraliza o jogador e trava a câmera nas pontas do mapa
atualizar_camera:

        la t0, jogador_x
        lw t1, 0(t0)
        addi t1, t1, -154            # jogador no meio da tela: (320 - 12) / 2

        la t0, mapa_atual
        lw t0, 0(t0)
        lw t2, 0(t0)
        slli t2, t2, 4
        addi t2, t2, -320            # máximo = largura do mapa - largura da tela

        ble t1, t2, ac_max_ok
        mv t1, t2

    ac_max_ok: # mínimo = 0 (começo do mapa)
        bgez t1, ac_guarda
        li t1, 0

    ac_guarda: # salva a nova posição da câmera
        la t0, camera_x
        sw t1, 0(t0)
        ret
