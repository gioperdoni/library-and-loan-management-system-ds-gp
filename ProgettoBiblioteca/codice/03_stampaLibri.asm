# STAMPA TUTTI I LIBRI ATTIVI - metodo 3
.text
stampaTuttiLibri:

    li $v0, 4 # Stampa il titolo della sezione
    la $a0, msgTitoloLibri
    syscall
    
    # 1) Caricamento dati
    lw $t0, numLibri # Carica il numero di libri totali presenti
    beqz $t0, nessunLibro # Se il database è vuoto, termina
    la $t1, libri # t1 -> Indirizzo iniziale dell'array
    li $t2, 0 # t2 -> Indice del ciclo

cicloStampaLibri:

    beq $t2, $t0, fineStampaLibri # Controlla se abbiamo raggiunto la fine
    lw $t3, 28($t1) # Controlla se il libro è attivo
    beqz $t3, prossimoLibro

    # 1) Stampa ID
    li $v0, 4
    la $a0, msglblID
    syscall
    lw $a0, 0($t1)
    li $v0, 1
    syscall

    # 2) Stampa titolo
    li $v0, 4
    la $a0, msglblTitolo
    syscall

    lw $a0, 4($t1)
    li $v0, 4
    syscall

    # 3) Stampa autore
    li $v0, 4
    la $a0, msglblAutore
    syscall

    lw $a0, 8($t1)
    li $v0, 4
    syscall

    # 4) Stampa anno
    li $v0, 4
    la $a0, msglblAnno
    syscall

    lw $a0, 12($t1)
    li $v0, 1
    syscall

    # 5) Stampa categoria
    li $v0, 4
    la $a0, msglblCategoria
    syscall

    lw $a0, 16($t1)
    li $v0, 4
    syscall

    # 6) Stampa copie totali
    li $v0, 4
    la $a0, msglblTotali
    syscall

    lw $a0, 20($t1)
    li $v0, 1
    syscall

    # 7) Stampa copie disponibili
    li $v0, 4
    la $a0, msglblDisponibili
    syscall

    lw $a0, 24($t1)
    li $v0, 1
    syscall

    # 8) Stampa stato attivo
    li $v0, 4
    la $a0, msglblAttivo
    syscall

    lw $a0, 28($t1)
    li $v0, 1
    syscall

    # 9) Vai a capo
    li $v0, 4
    la $a0, nuovaRiga
    syscall

prossimoLibro:
    addi $t1, $t1, 32 # Passa al record successivo (32 byte)
    addi $t2, $t2, 1 # Incrementa l'indice

    j cicloStampaLibri

nessunLibro:
    li $v0, 4
    la $a0, msgNessunLibro
    syscall

    jr $ra

fineStampaLibri:
    jr $ra
