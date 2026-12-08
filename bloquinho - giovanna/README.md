# AOC · Giovanna

O jogo é uma demo de plataforma em Assembly RISC-V para o simulador FPGRARS. O bloquinho anda por mapas maiores que a tela, montados com blocos de 16 × 16 pixels, e a câmera acompanha o personagem até as bordas do mapa. A demo tem duas fases, cada uma com seu mapa, sua cor de céu, uma nota musical tocada ao entrar e um cenário próprio. Ao chegar na bandeira, no fim do mapa, o jogo carrega a fase seguinte. O fundo usa parallax: nuvens, montanhas e prédios andam em velocidades diferentes da câmera, o que dá sensação de profundidade, e as nuvens da primeira fase também se movem sozinhas com o vento.

As teclas **A** e **D** movem o bloquinho para a esquerda e para a direita. As teclas **1** e **2** levam direto à fase 1 ou à fase 2, e **ESC** fecha o jogo.
