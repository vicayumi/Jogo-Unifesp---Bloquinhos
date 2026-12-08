# Fonte mínima 3 x 5 usada no cronômetro, no placar e na pergunta.

.data
.align 2
# fonte mínima: 3 x 5 pixels por caractere, 15 bits numa half
# (bit 14 = canto de cima à esquerda; cada linha são 3 bits).
# Índice = caractere - '/' (47). Caracteres sem desenho ficam em branco.
fonte:
.half 0b001001010100100    # '/'
.half 0b111101101101111    # '0'
.half 0b010110010010111    # '1'
.half 0b111001111100111    # '2'
.half 0b111001111001111    # '3'
.half 0b101101111001001    # '4'
.half 0b111100111001111    # '5'
.half 0b111100111101111    # '6'
.half 0b111001001010010    # '7'
.half 0b111101111101111    # '8'
.half 0b111101111001111    # '9'
.half 0b000010000010000    # ':'
.half 0                    # ';'
.half 0                    # '<'
.half 0                    # '='
.half 0                    # '>'
.half 0b111001010000010    # '?'
.half 0                    # '@'
.half 0                    # 'A'
.half 0                    # 'B'
.half 0b111100100100111    # 'C'
.half 0                    # 'D'
.half 0b111100111100111    # 'E'
.align 2
