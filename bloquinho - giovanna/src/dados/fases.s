# Registro de cada fase: mapa, x inicial, cor do céu, nota musical, cenário e próxima fase.

.data
.align 2
mapa_atual:     .word 0              # endereço do mapa da fase atual
fase_atual:     .word 0              # endereço do registro da fase carregada agora
#               mapa,   x,  céu,  nota, cenário,          próxima
fase_1:         .word mapa_1, 40, 0xE8, 60, desenhar_cenario, fase_2
fase_2:         .word mapa_2, 40, 0x27, 67, cenario_cidade,   fase_1
