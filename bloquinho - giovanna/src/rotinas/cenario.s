# Cenários de fundo com parallax: campo (fase 1) e cidade (fase 2).

.data
.align 2
nuvem_vento:    .word 0              # contador para as nuvens andarem sozinhas

.text
# desenhar_cenario: a0 = frame.  Nuvens, montanhas longe e montanhas perto
desenhar_cenario:
        addi sp, sp, -16
        sw ra, 0(sp)
        sw s1, 4(sp)
        sw s2, 8(sp)
        sw s3, 12(sp)

        mv s1, a0
        la t0, nuvem_vento           # vento: 1 pixel a cada 4 quadros
        lw t1, 0(t0)
        addi t1, t1, 1
        sw t1, 0(t0)
        srli t2, t1, 2

        la t0, camera_x              # nuvens andam ~1/10 da câmera
        lw t0, 0(t0)
        li t1, 26
        mul t0, t0, t1
        srli t0, t0, 8
        add t0, t0, t2
        li t1, 160
        remu t0, t0, t1
        sub s2, zero, t0
        li s3, 3

    dc_nuvem: # cada grupo de nuvens se repete a cada 160 pixels
        mv a0, s2
        li a1, 40
        li a2, 56
        li a3, 14
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo
        addi a0, s2, 14
        li a1, 30
        li a2, 28
        li a3, 10
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo
        addi a0, s2, 80
        li a1, 64
        li a2, 40
        li a3, 10
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo

        addi a0, s2, 90
        li a1, 56
        li a2, 20
        li a3, 8
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo

        addi a0, s2, 100
        li a1, 14
        li a2, 36
        li a3, 10
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo
        addi a0, s2, 108
        li a1, 6
        li a2, 18
        li a3, 8
        li a4, COR_NUVEM
        mv a5, s1
        call preencher_retangulo

        addi s2, s2, 160
        addi s3, s3, -1
        bnez s3, dc_nuvem


        la t0, camera_x              # montanhas longe andam 1/4 da câmera
        lw t0, 0(t0)
        li t1, 64
        mul t0, t0, t1
        srli t0, t0, 8
        li t1, 120
        remu t0, t0, t1
        sub s2, zero, t0
        li s3, 4

    dc_longe: # montanhas longe, a cada 120 pixels
        mv a0, s2
        li a1, 120
        li a2, 70
        li a3, 88
        li a4, COR_MONTANHA_LONGE

        mv a5, s1
        call preencher_retangulo
        addi s2, s2, 120
        addi s3, s3, -1
        bnez s3, dc_longe

        la t0, camera_x              # montanhas perto andam 5/8 da câmera
        lw t0, 0(t0)
        li t1, 160
        mul t0, t0, t1
        srli t0, t0, 8
        li t1, 120
        remu t0, t0, t1
        sub s2, zero, t0
        addi s2, s2, 60
        li s3, 4

    dc_perto: # montanhas perto, a cada 120 pixels
        mv a0, s2
        li a1, 164
        li a2, 44
        li a3, 44
        li a4, COR_MONTANHA_PERTO

        mv a5, s1
        call preencher_retangulo
        addi s2, s2, 120
        addi s3, s3, -1
        bnez s3, dc_perto

        lw ra, 0(sp)
        lw s1, 4(sp)
        lw s2, 8(sp)
        lw s3, 12(sp)
        addi sp, sp, 16
        ret

# cenario_cidade: a0 = frame.  Sol, prédios longe e prédios perto
cenario_cidade:
    addi sp, sp, -16
    sw ra, 0(sp)
    sw s1, 4(sp)
    sw s2, 8(sp)
    sw s3, 12(sp)
    mv s1, a0

    li a0, 240                       # sol parado no céu
    li a1, 24
    li a2, 32
    li a3, 32
    li a4, COR_SOL
    mv a5, s1
    call preencher_retangulo

    la t0, camera_x                  # prédios longe andam 1/4 da câmera
    lw t0, 0(t0)
    li t1, 64
    mul t0, t0, t1
    srli t0, t0, 8
    li t1, 80
    remu t0, t0, t1
    sub s2, zero, t0
    li s3, 5

cc_longe: # prédios longe, a cada 80 pixels
    mv a0, s2
    li a1, 96
    li a2, 48
    li a3, 112
    li a4, COR_PREDIO_LONGE
    mv a5, s1
    call preencher_retangulo
    addi s2, s2, 80
    addi s3, s3, -1
    bnez s3, cc_longe

    la t0, camera_x                  # prédios perto andam 5/8 da câmera
    lw t0, 0(t0)
    li t1, 160
    mul t0, t0, t1
    srli t0, t0, 8
    li t1, 100
    remu t0, t0, t1
    sub s2, zero, t0
    addi s2, s2, 50
    li s3, 4

cc_perto: # prédios perto, a cada 100 pixels
    mv a0, s2
    li a1, 144
    li a2, 40
    li a3, 64
    li a4, COR_PREDIO_PERTO
    mv a5, s1
    call preencher_retangulo
    addi s2, s2, 100
    addi s3, s3, -1
    bnez s3, cc_perto

    lw ra, 0(sp)
    lw s1, 4(sp)
    lw s2, 8(sp)
    lw s3, 12(sp)
    addi sp, sp, 16
    ret
