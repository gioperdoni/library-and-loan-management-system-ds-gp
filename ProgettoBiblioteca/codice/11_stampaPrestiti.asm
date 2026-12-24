
# Dati della stampa dei prestiti attivi (punto 11)

.data
titoloPrestitiAttivi:       .asciiz "\n========== PRESTITI ATTIVI ==========\n"
messaggioNessunPrestito:    .asciiz "Nessun prestito presente nel database.\n"
messaggioNessunAttivo:      .asciiz "Nessun prestito attivo.\n"
messaggioTotaleAttivi:      .asciiz "\nPrestiti attivi: "

.text
# Stampa di tutti i prestiti attivi

# Un prestito e' attivo se il libro non e' ancora stato restituito,
# cioe' se il returned flag (offset 20) vale 0.
# Scorre tutto il database prestiti e stampa ogni prestito attivo,
# poi il numero totale di prestiti attivi.

# Registri in uso:
# $s0 = numero di prestiti presenti (numPrestiti)
# $s1 = indirizzo del record corrente
# $s2 = indice del ciclo
# $s3 = numero di prestiti attivi trovati
# Usiamo registri $s perche' devono sopravvivere alla jal a stampaRecordPrestito

stampaPrestitiAttivi:
    # Salvataggio dei registri in stack
    addi $sp, $sp, -20
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)

    # Intestazione
    li $v0, 4
    la $a0, titoloPrestitiAttivi
    syscall

    # Controllo se il database e vuoto
    lw $s0, numPrestiti
    beqz $s0, prestitiAttiviDatabaseVuoto

    # Scansione di tutti i prestiti
    la $s1, prestiti         # Primo record
    li $s2, 0                # Indice = 0
    li $s3, 0                # Prestiti attivi = 0

cicloPrestitiAttivi:
    beq $s2, $s0, fineScansionePrestitiAttivi

    # Saltiamo i prestiti gia' restituiti (returned flag, offset 20)
    lw $t0, 20($s1)
    bnez $t0, prossimoPrestitoAttivo

    # Prestito attivo: stampa il record e va a capo
    move $a0, $s1
    jal stampaRecordPrestito

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    addi $s3, $s3, 1

prossimoPrestitoAttivo:
    # Passa al record successivo (24 byte)
    addi $s1, $s1, 24
    addi $s2, $s2, 1

    j cicloPrestitiAttivi

fineScansionePrestitiAttivi:
    beqz $s3, nessunPrestitoAttivo

    # Stampa il totale dei prestiti attivi
    li $v0, 4
    la $a0, messaggioTotaleAttivi
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineStampaPrestitiAttivi

# Casi particolari
nessunPrestitoAttivo:
    li $v0, 4
    la $a0, messaggioNessunAttivo
    syscall

    j fineStampaPrestitiAttivi

prestitiAttiviDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunPrestito
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineStampaPrestitiAttivi:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    addi $sp, $sp, 20

    jr $ra


# Procedura che stampa un solo prestito
# Input: $a0 = indirizzo del record da stampare

# Stampa ID prestito, ID utente, ID libro, giorno prestito e giorno restituzione.
# NON va a capo alla fine: cosi' il chiamante puo' aggiungere altri campi sulla
# stessa riga (es. i giorni di ritardo nel punto 12).
# Usa solo $t5 e non chiama altre procedure: non salviamo nulla sullo stack

stampaRecordPrestito:
    # Copia l'indirizzo del record: $a0 serve alle syscall
    move $t5, $a0

    # Stampa ID prestito (offset 0)
    li $v0, 4
    la $a0, msglblID
    syscall

    lw $a0, 0($t5)
    li $v0, 1
    syscall

    # Stampa ID utente (offset 4)
    li $v0, 4
    la $a0, labelIDUtente
    syscall

    lw $a0, 4($t5)
    li $v0, 1
    syscall

    # Stampa ID libro (offset 8)
    li $v0, 4
    la $a0, labelIDLibro
    syscall

    lw $a0, 8($t5)
    li $v0, 1
    syscall

    # Stampa giorno del prestito (offset 12)
    li $v0, 4
    la $a0, labelGiornoPrestito
    syscall

    lw $a0, 12($t5)
    li $v0, 1
    syscall

    # Stampa giorno di restituzione previsto (offset 16)
    li $v0, 4
    la $a0, labelGiornoRestituzione
    syscall

    lw $a0, 16($t5)
    li $v0, 1
    syscall

    jr $ra
