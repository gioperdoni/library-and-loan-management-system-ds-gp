.data

# CAPACITA' MASSIME DEL DATABASE
.eqv MAX_PRESTITI 1000

# =====================================================
# DATABASE: PRESTITI
# Ogni prestito occupa 24 byte (6 parole da 4 byte).
#
# Struttura:
# 0  = ID prestito
# 4  = ID utente
# 8  = ID libro
# 12 = Giorno prestito
# 16 = Giorno restituzione
# 20 = Returned flag (1 = restituito, 0 = non restituito)
# =====================================================

.align 2
numPrestiti: .word 0

prestiti:
.space 24000


.align 2

prestitiPredefiniti:

    # Matteo Bianchi
    .word 1,  3,  1,  01122026, 01012027, 1
    .word 2,  3,  8,  02122026, 02012027, 1
    .word 3,  3,  14,  03122026, 03012027, 1
    .word 4,  3,  5,  04122026, 04012027, 1

    # Valentina Bianchi
    .word 5,  5,  1,  01122026, 01012027, 1
    .word 6,  5,  5,  02122026, 02012027, 1
    .word 7,  5,  19,  03122026, 03012027, 1
    .word 8,  5,  13,  04122026, 04012027, 1

    # Marco Rossi
    .word 9,  11,  1,  01122026, 01012027, 1
    .word 10,  11,  5, 01122026, 01012027, 1
    .word 11,  11,  19,  02122026, 02012027, 1
    .word 12,  11,  13,  02122026, 02012027, 1
    .word 13,  11,  14,  03122026, 03012027, 1
    .word 14,  11,  8,  03122026, 03012027, 1
    .word 15,  11,  7,  03122026, 03012027, 1

    # Giovanna Verdi
    .word 16,  19,  1,  12122026, 12012027, 1
    .word 17,  19,  5,  12122026, 12012027, 1
    .word 18,  19,  19,  12122026, 12012027, 1
    .word 19,  19,  13,  12122026, 12012027, 1

    # Matteo Rossi
    .word 20,  13,  1,  14122026, 14012027, 1