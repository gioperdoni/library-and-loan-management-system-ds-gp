.text

# =====================================================
# STAMPA TUTTI I LIBRI ATTIVI
# =====================================================

stampaTuttiLibri:

    # Stampa il titolo della sezione
    li $v0, 4
    la $a0, titoloLibri
    syscall

    # Carica il numero di libri presenti
    lw $t0, numLibri

    # Se il database è vuoto, termina
    beqz $t0, nessunLibro

    # Indirizzo iniziale dell'array
    la $t1, libri

    # Indice del ciclo
    li $t2, 0


cicloStampaLibri:

    # Controlla se abbiamo raggiunto la fine
    beq $t2, $t0, fineStampaLibri

    # Controlla se il libro è attivo (offset 28)
    lw $t3, 28($t1)
    beqz $t3, prossimoLibro

    # -------------------------
    # STAMPA ID
    # -------------------------
    li $v0, 4
    la $a0, labelID
    syscall

    lw $a0, 0($t1)
    li $v0, 1
    syscall

    # -------------------------
    # STAMPA TITOLO
    # -------------------------
    li $v0, 4
    la $a0, labelTitolo
    syscall

    lw $a0, 4($t1)
    li $v0, 4
    syscall

    # -------------------------
    # STAMPA AUTORE
    # -------------------------
    li $v0, 4
    la $a0, labelAutore
    syscall

    lw $a0, 8($t1)
    li $v0, 4
    syscall

    # -------------------------
    # STAMPA ANNO
    # -------------------------
    li $v0, 4
    la $a0, labelAnno
    syscall

    lw $a0, 12($t1)
    li $v0, 1
    syscall

    # -------------------------
    # STAMPA CATEGORIA
    # -------------------------
    li $v0, 4
    la $a0, labelCategoria
    syscall

    lw $a0, 16($t1)
    li $v0, 4
    syscall

    # -------------------------
    # STAMPA COPIE TOTALI
    # -------------------------
    li $v0, 4
    la $a0, labelTotali
    syscall

    lw $a0, 20($t1)
    li $v0, 1
    syscall

    # -------------------------
    # STAMPA COPIE DISPONIBILI
    # -------------------------
    li $v0, 4
    la $a0, labelDisponibili
    syscall

    lw $a0, 24($t1)
    li $v0, 1
    syscall

    # -------------------------
    # STAMPA STATO ATTIVO
    # -------------------------
    li $v0, 4
    la $a0, labelAttivo
    syscall

    lw $a0, 28($t1)
    li $v0, 1
    syscall

    # Vai a capo
    li $v0, 4
    la $a0, nuovaRiga
    syscall


prossimoLibro:

    # Passa al record successivo (32 byte)
    addi $t1, $t1, 32

    # Incrementa l'indice
    addi $t2, $t2, 1

    j cicloStampaLibri


nessunLibro:

    li $v0, 4
    la $a0, messaggioNessunLibro
    syscall

    jr $ra


fineStampaLibri:

    jr $ra
