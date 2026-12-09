
.data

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

.eqv MAX_PRESTITI 1000 #Capacita massima database

.align 2

# =====================================================
# DATABASE PREDEFINITO
# 20 PRESTITI DA CARICARE CON L'OPZIONE 0
# =====================================================

prestitiPredefiniti:

    # ID prestito, ID utente, ID libro, giorno prestito, giorno restituzione, restituito

    # --- Prestiti utente 1 ---
    .word 1,  1,  3,  100, 114, 1
    .word 2,  1,  8,  120, 134, 0

    # --- Prestiti utente 3 ---
    .word 3,  3,  5,  105, 119, 1
    .word 4,  3,  12, 125, 139, 0

    # --- Prestiti utente 5 ---
    .word 5,  5,  2,  110, 124, 1

    # --- Prestiti utente 6 ---
    .word 6,  6,  15, 130, 144, 1

    # --- Prestiti utente 9 ---
    .word 7,  9,  7,  135, 149, 0

    # --- Prestiti utente 10 ---
    .word 8,  10, 4,  140, 154, 1

    # --- Prestiti utente 11 ---
    .word 9,  11, 9,  145, 159, 0

    # --- Prestiti utente 13 ---
    .word 10, 13, 1,  150, 164, 1
    .word 11, 13, 18, 165, 179, 0

    # --- Prestiti utente 14 ---
    .word 12, 14, 6,  155, 169, 1

    # --- Prestiti utente 15 ---
    .word 13, 15, 11, 160, 174, 0

    # --- Prestiti utente 16 ---
    .word 14, 16, 13, 170, 184, 1
    .word 15, 16, 20, 185, 199, 0

    # --- Prestiti utente 17 ---
    .word 16, 17, 14, 175, 189, 1

    # --- Prestiti utente 19 ---
    .word 17, 19, 16, 190, 204, 0

    # --- Prestiti utente 20 ---
    .word 18, 20, 10, 195, 209, 1
    .word 19, 20, 17, 210, 224, 0

    # --- Ulteriore prestito ---
    .word 20, 2,  19, 215, 229, 1

    # =====================================================
    # DATABASE ATTIVO
    # Ogni prestito occupa 24 byte
    # 1000 prestiti * 24 byte = 24000 byte
    # =====================================================

    .align 2
    numPrestiti: .word 0
    prestiti:
    .space 24000