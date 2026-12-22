.data

# =====================================================
# MESSAGGI: LIBRI PIU' PRESTATI
# =====================================================

msgTitoloLibriPiuPrestati:  .asciiz "\n===== CLASSIFICA LIBRI PIU' PRESTATI =====\n"
msgNumeroPrestitiLibro:     .asciiz " | Copie in prestito: "
msgNessunPrestitoLibri:     .asciiz "\nNessun libro e' attualmente in prestito.\n"

.text

# =====================================================
# 14) PROCEDURA: stampaLibriPiuPrestati
#
# Stampa TUTTI i libri attualmente in prestito, in ordine
# decrescente di numero di copie prestate: per primi i libri
# piu' prestati, per ultimi quelli prestati una sola volta.
# I libri mai prestati (0 copie in prestito) non vengono stampati.
# A parita' di copie in prestito i libri compaiono in ordine di
# inserimento nel database.
#
# Il numero di copie in prestito di un libro si ricava dal record
# del libro come
#     copie totali (offset 20) - copie disponibili (offset 24)
# perche' ogni copia prestata fa scendere le copie disponibili.
#
# Algoritmo (nessun array di appoggio, quindi nessun ordinamento vero
# e proprio: si stampa "per livelli"):
#   1a passata: trova il massimo numero di copie in prestito (MAX).
#   2a fase:    per livello = MAX, MAX-1, ..., 1 scorre tutto il
#               database e stampa i libri attivi che hanno
#               esattamente quel numero di copie in prestito.
# Cosi' l'output esce gia' ordinato dal piu' prestato al meno prestato.
#
# E' una procedura "foglia" (non chiama altre procedure con jal),
# quindi usa solo registri $t e non serve salvare nulla sullo stack.
#   $t0 = puntatore al record libro corrente (32 byte)
#   $t1 = indice del ciclo sui libri
#   $t2 = numero di libri nel database
#   $t3 = massimo numero di copie in prestito trovato
#   $t4 = copie in prestito del libro corrente
#   $t5 = registro di appoggio
#   $t6 = livello corrente (numero di copie in prestito da stampare)
# =====================================================

stampaLibriPiuPrestati:

    # Intestazione
    li $v0, 4
    la $a0, msgTitoloLibriPiuPrestati
    syscall

    # Database libri vuoto?
    lw $t2, numLibri
    beqz $t2, libriPiuPrestatiDbVuoto

    li $t3, 0                   # massimo iniziale = 0

    # ---------------- 1a PASSATA: ricerca del massimo ----------------

    la $t0, libri
    li $t1, 0

cicloMassimoLibri:

    beq $t1, $t2, fineCicloMassimoLibri

    lw $t5, 28($t0)             # active flag (offset 28)
    beqz $t5, prossimoMassimoLibro   # libro eliminato: ignora

    lw $t4, 20($t0)             # copie totali
    lw $t5, 24($t0)             # copie disponibili
    sub $t4, $t4, $t5           # copie in prestito = totali - disponibili

    ble $t4, $t3, prossimoMassimoLibro
    move $t3, $t4               # nuovo massimo

prossimoMassimoLibro:

    addi $t0, $t0, 32           # prossimo libro
    addi $t1, $t1, 1
    j cicloMassimoLibri

fineCicloMassimoLibri:

    # Massimo 0 = nessuna copia attualmente in prestito
    beqz $t3, libriPiuPrestatiNessunPrestito

    # ---------------- 2a FASE: stampa per livelli decrescenti ----------------

    move $t6, $t3               # si parte dal livello piu' alto (il massimo)

cicloLivelloPrestiti:

    beqz $t6, fineLibriPiuPrestati   # livello 0 raggiunto: classifica finita

    la $t0, libri               # ad ogni livello si riscorre tutto il database
    li $t1, 0

cicloStampaLibriPiuPrestati:

    beq $t1, $t2, fineScansioneLivello

    lw $t5, 28($t0)
    beqz $t5, prossimoStampaLibroPiuPrestato

    lw $t4, 20($t0)
    lw $t5, 24($t0)
    sub $t4, $t4, $t5           # copie in prestito di questo libro

    bne $t4, $t6, prossimoStampaLibroPiuPrestato   # non e' di questo livello

    # ID
    li $v0, 4
    la $a0, labelID
    syscall
    lw $a0, 0($t0)
    li $v0, 1
    syscall

    # Titolo
    li $v0, 4
    la $a0, labelTitolo
    syscall
    lw $a0, 4($t0)
    li $v0, 4
    syscall

    # Autore
    li $v0, 4
    la $a0, labelAutore
    syscall
    lw $a0, 8($t0)
    li $v0, 4
    syscall

    # Copie in prestito (= livello corrente $t6)
    li $v0, 4
    la $a0, msgNumeroPrestitiLibro
    syscall
    move $a0, $t6
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

prossimoStampaLibroPiuPrestato:

    addi $t0, $t0, 32
    addi $t1, $t1, 1
    j cicloStampaLibriPiuPrestati

fineScansioneLivello:

    addi $t6, $t6, -1           # passa al livello inferiore
    j cicloLivelloPrestiti

libriPiuPrestatiDbVuoto:

    li $v0, 4
    la $a0, messaggioNessunLibro
    syscall
    jr $ra

libriPiuPrestatiNessunPrestito:

    li $v0, 4
    la $a0, msgNessunPrestitoLibri
    syscall

fineLibriPiuPrestati:

    jr $ra