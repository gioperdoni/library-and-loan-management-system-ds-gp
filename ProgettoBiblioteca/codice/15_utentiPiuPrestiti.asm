# METODO 15
.data

# =====================================================
# MESSAGGI: UTENTI CON PIU' PRESTITI
# =====================================================

msgTitoloUtentiPiuPrestiti: .asciiz "\n===== CLASSIFICA UTENTI CON PIU' PRESTITI =====\n"
msgNumeroPrestitiUtente:    .asciiz " | Prestiti attuali: "
msgNessunPrestitoUtenti:    .asciiz "\nNessun utente ha attualmente libri in prestito.\n"

.text

# =====================================================
# 15) PROCEDURA: stampaUtentiPiuPrestiti
#
# Stampa TUTTI gli utenti che hanno almeno un prestito in corso,
# in ordine decrescente di numero di prestiti: per primi gli utenti
# con piu' prestiti, per ultimi quelli con un solo prestito.
# Gli utenti senza prestiti (0) non vengono stampati.
# A parita' di prestiti gli utenti compaiono in ordine di
# inserimento nel database.
#
# Il numero di prestiti di un utente si legge direttamente dal suo
# record (campo "Numero prestiti attuali", offset 20), che viene
# incrementato da prestitoLibro e decrementato da restituisciLibri.
#
# Algoritmo (nessun array di appoggio: si stampa "per livelli"):
#   1a passata: trova il massimo numero di prestiti (MAX).
#   2a fase:    per livello = MAX, MAX-1, ..., 1 scorre tutto il
#               database e stampa gli utenti attivi che hanno
#               esattamente quel numero di prestiti.
# Cosi' l'output esce gia' ordinato dal piu' al meno "prestatore".
#
# E' una procedura "foglia" (non chiama altre procedure con jal),
# quindi usa solo registri $t e non serve salvare nulla sullo stack.
#   $t0 = puntatore al record utente corrente (24 byte)
#   $t1 = indice del ciclo sugli utenti
#   $t2 = numero di utenti nel database
#   $t3 = massimo numero di prestiti trovato
#   $t4 = prestiti dell'utente corrente
#   $t5 = registro di appoggio
#   $t6 = livello corrente (numero di prestiti da stampare)
# =====================================================

stampaUtentiPiuPrestiti:

    # Intestazione
    li $v0, 4
    la $a0, msgTitoloUtentiPiuPrestiti
    syscall

    # Database utenti vuoto?
    lw $t2, numUtenti
    beqz $t2, utentiPiuPrestitiDbVuoto

    li $t3, 0                   # massimo iniziale = 0

    # ---------------- 1a PASSATA: ricerca del massimo ----------------

    la $t0, utenti
    li $t1, 0

cicloMassimoUtenti:

    beq $t1, $t2, fineCicloMassimoUtenti

    lw $t5, 16($t0)             # active flag (offset 16)
    beqz $t5, prossimoMassimoUtente   # utente eliminato: ignora

    lw $t4, 20($t0)             # prestiti attuali (offset 20)

    ble $t4, $t3, prossimoMassimoUtente
    move $t3, $t4               # nuovo massimo

prossimoMassimoUtente:

    addi $t0, $t0, 24           # prossimo utente
    addi $t1, $t1, 1
    j cicloMassimoUtenti

fineCicloMassimoUtenti:

    # Massimo 0 = nessun utente ha prestiti in corso
    beqz $t3, utentiPiuPrestitiNessunPrestito

    # ---------------- 2a FASE: stampa per livelli decrescenti ----------------

    move $t6, $t3               # si parte dal livello piu' alto (il massimo)

cicloLivelloUtenti:

    beqz $t6, fineUtentiPiuPrestiti   # livello 0 raggiunto: classifica finita

    la $t0, utenti              # ad ogni livello si riscorre tutto il database
    li $t1, 0

cicloStampaUtentiPiuPrestiti:

    beq $t1, $t2, fineScansioneLivelloUtenti

    lw $t5, 16($t0)
    beqz $t5, prossimoStampaUtentePiuPrestiti

    lw $t4, 20($t0)             # prestiti di questo utente

    bne $t4, $t6, prossimoStampaUtentePiuPrestiti   # non e' di questo livello

    # ID
    li $v0, 4
    la $a0, msglblID
    syscall
    lw $a0, 0($t0)
    li $v0, 1
    syscall

    # Nome
    li $v0, 4
    la $a0, msglblNome
    syscall
    lw $a0, 4($t0)
    li $v0, 4
    syscall

    # Cognome
    li $v0, 4
    la $a0, msglblCognome
    syscall
    lw $a0, 8($t0)
    li $v0, 4
    syscall

    # Prestiti attuali (= livello corrente $t6)
    li $v0, 4
    la $a0, msgNumeroPrestitiUtente
    syscall
    move $a0, $t6
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

prossimoStampaUtentePiuPrestiti:

    addi $t0, $t0, 24
    addi $t1, $t1, 1
    j cicloStampaUtentiPiuPrestiti

fineScansioneLivelloUtenti:

    addi $t6, $t6, -1           # passa al livello inferiore
    j cicloLivelloUtenti

utentiPiuPrestitiDbVuoto:

    li $v0, 4
    la $a0, messaggioNessunUtente
    syscall
    jr $ra

utentiPiuPrestitiNessunPrestito:

    li $v0, 4
    la $a0, msgNessunPrestitoUtenti
    syscall

fineUtentiPiuPrestiti:

    jr $ra
