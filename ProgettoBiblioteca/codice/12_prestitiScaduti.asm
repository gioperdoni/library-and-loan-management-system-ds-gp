
# Dati della stampa dei prestiti scaduti (punto 12)

.data
messaggioGiornoCorrente:  .asciiz "\nInserisci il giorno corrente: "
messaggioGiornoNo:        .asciiz "Giorno non valido (deve essere maggiore di 0).\n"
titoloPrestitiScaduti:    .asciiz "\n---------- PRESTITI SCADUTI ----------\n"
labelRitardo:             .asciiz " | Giorni di ritardo: "
messaggioNessunScaduto:   .asciiz "\nNessun prestito scaduto alla data indicata.\n"
messaggioTotaleScaduti:   .asciiz "\nPrestiti scaduti: "

.text
# Stampa dei prestiti scaduti dato il giorno corrente

# Chiede il giorno corrente e stampa tutti i prestiti scaduti, cioe' quelli:
#   - non ancora restituiti   (returned flag, offset 20, = 0)
#   - con giorno di restituzione previsto (offset 16) < giorno corrente
# Per ogni prestito scaduto stampa anche i giorni di ritardo
# (giorno corrente - giorno di restituzione previsto).

# Procedure riutilizzate:
# stampaRecordPrestito (stampaPrestiti.asm) -> stampa di un prestito

# Registri in uso:
# $s0 = numero di prestiti presenti (numPrestiti)
# $s1 = indirizzo del record corrente
# $s2 = indice del ciclo
# $s3 = numero di prestiti scaduti trovati
# $s4 = giorno corrente inserito dall'utente

stampaPrestitiScaduti:
    # Salvataggio dei registri in stack (6 parole = 24 byte)
    addi $sp, $sp, -24
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)

    # Controllo se il database e vuoto
    lw $s0, numPrestiti
    beqz $s0, prestitiScadutiDatabaseVuoto

# Lettura del giorno corrente
richiediGiornoCorrente:
    li $v0, 4
    la $a0, messaggioGiornoCorrente
    syscall

    li $v0, 5
    syscall

    # I giorni partono da 1: un valore <= 0 non e' valido
    blez $v0, giornoNonValido

    move $s4, $v0            # $s4 = giorno corrente

    # Scansione di tutti i prestiti
    la $s1, prestiti         # Primo record
    li $s2, 0                # Indice = 0
    li $s3, 0                # Prestiti scaduti = 0

cicloPrestitiScaduti:
    beq $s2, $s0, fineScansioneScaduti

    # Saltiamo i prestiti gia' restituiti (returned flag, offset 20)
    lw $t0, 20($s1)
    bnez $t0, prossimoPrestitoScaduto

    # Se giorno corrente <= giorno restituzione previsto, non e' scaduto
    lw $t1, 16($s1)
    ble $s4, $t1, prossimoPrestitoScaduto

    # Al primo risultato stampa l'intestazione
    bnez $s3, stampaRisultatoScaduto

    li $v0, 4
    la $a0, titoloPrestitiScaduti
    syscall

stampaRisultatoScaduto:
    # Stampa il record (senza andare a capo)
    move $a0, $s1
    jal stampaRecordPrestito

    # Stampa i giorni di ritardo sulla stessa riga
    li $v0, 4
    la $a0, labelRitardo
    syscall

    # Rileggiamo il giorno di restituzione: dopo una jal i registri $t
    # non sono garantiti (convenzione MIPS)
    lw $t1, 16($s1)
    sub $a0, $s4, $t1        # ritardo = giorno corrente - giorno restituzione
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    addi $s3, $s3, 1

prossimoPrestitoScaduto:
    # Passa al record successivo (24 byte)
    addi $s1, $s1, 24
    addi $s2, $s2, 1

    j cicloPrestitiScaduti

fineScansioneScaduti:
    beqz $s3, nessunPrestitoScaduto

    # Stampa il totale dei prestiti scaduti
    li $v0, 4
    la $a0, messaggioTotaleScaduti
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineStampaPrestitiScaduti

# Gestione eccezioni e casi particolari
giornoNonValido:
    li $v0, 4
    la $a0, messaggioGiornoNo
    syscall

    j richiediGiornoCorrente

nessunPrestitoScaduto:
    li $v0, 4
    la $a0, messaggioNessunScaduto
    syscall

    j fineStampaPrestitiScaduti

prestitiScadutiDatabaseVuoto:
    li $v0, 4
    la $a0, nuovaRiga
    syscall

    li $v0, 4
    la $a0, messaggioNessunPrestito      # definito in stampaPrestiti.asm
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineStampaPrestitiScaduti:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    lw $s4, 20($sp)
    addi $sp, $sp, 24

    jr $ra
