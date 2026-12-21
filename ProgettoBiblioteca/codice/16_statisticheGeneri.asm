.data

# =====================================================
# MESSAGGI E DATI: STATISTICHE GENERI
# =====================================================

msgTitoloStatGeneri:   .asciiz "\n===== GENERI PIU' PRESTATI =====\n"
msgPrestitiGenere:     .asciiz " | Prestiti: "
msgNessunPrestitoGen:  .asciiz "\nNessun prestito registrato.\n"

# Due array paralleli (al massimo un genere diverso per libro, quindi 1000)
.align 2
statGeneriNomi:        .space 4000    # indirizzo della stringa del genere
statGeneriConta:       .space 4000    # numero di prestiti del genere

.text

# =====================================================
# 16) PROCEDURA: stampaStatisticheGeneri
#
# Conta tutti i prestiti registrati (anche quelli gia'
# restituiti), li raggruppa per genere del libro e stampa
# i generi dal piu' prestato al meno prestato.
#
#   $t0 = puntatore al prestito corrente
#   $t1 = prestiti ancora da leggere
#   $t2 = numero di generi diversi trovati
#   $t3 = indirizzo stringa del genere corrente
#   $t4 = indice sugli array
#   $t5, $t6, $t7 = registri di appoggio
# =====================================================

stampaStatisticheGeneri:

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $v0, 4
    la $a0, msgTitoloStatGeneri
    syscall

    lw $t1, numPrestiti
    beqz $t1, statGeneriNessunPrestito

    la $t0, prestiti
    li $t2, 0

# ---------------- 1a FASE: conteggio ----------------

statCicloPrestiti:

    beqz $t1, statStampa

    # Libro del prestito: libri + (ID - 1) * 32
    lw $t5, 8($t0)
    addi $t5, $t5, -1
    sll $t5, $t5, 5
    la $t6, libri
    add $t6, $t6, $t5
    lw $t3, 16($t6)                  # genere del libro

    li $t4, 0

statCercaGenere:

    beq $t4, $t2, statNuovoGenere

    sll $t5, $t4, 2
    lw $a0, statGeneriNomi($t5)
    move $a1, $t3
    jal statStessoGenere
    bnez $v0, statIncrementa

    addi $t4, $t4, 1
    j statCercaGenere

statNuovoGenere:

    sll $t5, $t4, 2
    sw $t3, statGeneriNomi($t5)
    sw $zero, statGeneriConta($t5)   # azzera (utile se richiamata piu' volte)
    addi $t2, $t2, 1

statIncrementa:

    sll $t5, $t4, 2
    lw $t6, statGeneriConta($t5)
    addi $t6, $t6, 1
    sw $t6, statGeneriConta($t5)

    addi $t0, $t0, 24                # prossimo prestito
    addi $t1, $t1, -1
    j statCicloPrestiti

# ---------------- 2a FASE: stampa decrescente ----------------
# Si cerca ogni volta il conteggio massimo, si stampa il
# genere e si azzera il suo contatore.

statStampa:

    li $t4, 0                        # indice
    li $t6, 0                        # massimo
    li $t7, 0                        # posizione del massimo (in byte)

statCercaMassimo:

    beq $t4, $t2, statFineMassimo

    sll $t5, $t4, 2
    lw $t3, statGeneriConta($t5)
    ble $t3, $t6, statProssimoMassimo
    move $t6, $t3
    move $t7, $t5

statProssimoMassimo:

    addi $t4, $t4, 1
    j statCercaMassimo

statFineMassimo:

    beqz $t6, statFine               # tutti gia' stampati

    # Nome del genere, carattere per carattere: i libri inseriti
    # da tastiera hanno un "\n" finale che non va stampato
    lw $t3, statGeneriNomi($t7)

statStampaNome:

    lb $a0, 0($t3)
    beqz $a0, statFineNome
    beq $a0, 10, statFineNome
    li $v0, 11
    syscall
    addi $t3, $t3, 1
    j statStampaNome

statFineNome:

    li $v0, 4
    la $a0, msgPrestitiGenere
    syscall

    li $v0, 1
    move $a0, $t6
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    sw $zero, statGeneriConta($t7)
    j statStampa

statGeneriNessunPrestito:

    li $v0, 4
    la $a0, msgNessunPrestitoGen
    syscall

statFine:

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# =====================================================
# PROCEDURA DI SUPPORTO: statStessoGenere
# Input:  $a0, $a1 = indirizzi delle due stringhe
# Output: $v0 = 1 se uguali, 0 se diverse
# Sia "\n" sia il byte zero valgono come fine stringa.
# =====================================================

statStessoGenere:

    lb $t8, 0($a0)
    lb $t9, 0($a1)

    bne $t8, 10, statControllaSecondo
    li $t8, 0

statControllaSecondo:

    bne $t9, 10, statConfronta
    li $t9, 0

statConfronta:

    bne $t8, $t9, statDiversi
    beqz $t8, statUguali

    addi $a0, $a0, 1
    addi $a1, $a1, 1
    j statStessoGenere

statUguali:

    li $v0, 1
    jr $ra

statDiversi:

    li $v0, 0
    jr $ra
