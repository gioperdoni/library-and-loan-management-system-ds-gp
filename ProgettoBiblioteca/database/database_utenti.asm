.data

# CAPACITA' MASSIME DEL DATABASE
.eqv MAX_UTENTI 1000

# =====================================================
# DATABASE: UTENTI
# Ogni utente occupa 24 byte (6 parole da 4 byte).
#
# Struttura:
# 0  = ID
# 4  = Indirizzo nome
# 8  = Indirizzo cognome
# 12 = Eta'
# 16 = Active flag (1 = attivo, 0 = eliminato)
# 20 = Numero prestiti attuali
# =====================================================


.align 2
numUtenti: .word 0

utenti:
.space 24000

.align 2 #Indica da dove cominciare a scrivere nel pool
offsetNomi: .word 37
offsetCognomi: .word 25

.align 2
poolNomi:
    nome1: .asciiz "Marco"
    nome2: .asciiz "Luca"
    nome3: .asciiz "Matteo"
    nome4: .asciiz "Giovanna"
    nome5: .asciiz "Valentina"

.space 64000

.align 2
poolCognomi:

    cognome1: .asciiz "Bianchi"
    cognome2: .asciiz "Neri"
    cognome3: .asciiz "Rossi"
    cognome4: .asciiz "Verdi"

.space 64000

.align 2
utentiPredefiniti:

    # --- Bianchi ---
    .word 1,  nome1, cognome1, 24, 1, 1
    .word 2,  nome2, cognome1, 35, 1, 0
    .word 3,  nome3, cognome1, 19, 1, 1
    .word 4,  nome4, cognome1, 42, 0, 0
    .word 5,  nome5, cognome1, 28, 1, 1

    # --- Neri ---
    .word 6,  nome1, cognome2, 51, 1, 0
    .word 7,  nome2, cognome2, 17, 1, 0
    .word 8,  nome3, cognome2, 63, 0, 0
    .word 9,  nome4, cognome2, 31, 1, 1
    .word 10, nome5, cognome2, 45, 1, 0

    # --- Rossi ---
    .word 11, nome1, cognome3, 22, 1, 0
    .word 12, nome2, cognome3, 38, 0, 0
    .word 13, nome3, cognome3, 56, 1, 1
    .word 14, nome4, cognome3, 29, 1, 0
    .word 15, nome5, cognome3, 71, 1, 0

    # --- Verdi ---
    .word 16, nome1, cognome4, 33, 1, 1
    .word 17, nome2, cognome4, 26, 1, 0
    .word 18, nome3, cognome4, 48, 0, 0
    .word 19, nome4, cognome4, 15, 1, 0
    .word 20, nome5, cognome4, 60, 1, 1