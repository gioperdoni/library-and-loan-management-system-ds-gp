# INSERIMENTO NUOVO UTENTE - metodo 2
.text

inserisciUtente:

    # 1) Verifico lo spazio disponibile
    lw $t0, numUtenti
    li $t1, MAX_UTENTI

    bge $t0, $t1, databaseUtentiPieno
    
    # 2) Calcolo la posizione nel Database
    la $t1, utenti # Carica in t1 l'indirizzo iniziale del database
    sll $t2, $t0, 4      # indice * 16 (spostamento di 4 bit)
    sll $t3, $t0, 3      # indice * 8
    add $t2, $t2, $t3    # indice * 24
    add $t1, $t1, $t2    # indirizzo record (ultimo utente)
    # t1 contiene l'indirizzo esatto da cui inizia il DB

    # 3) Calcolo della posizione nei pool (Ogni nome/cognome occupa 64 byte.)
    sll $t2, $t0, 6 # Ci spostiamo di 64 Byte per ogni nome e cognome
    la $t3, poolNomi
    add $t3, $t3, $t2
    la $t4, poolCognomi
    add $t4, $t4, $t2

    # 4) Inserisco il nome
    li $v0, 4
    la $a0, msgNome
    syscall

    li $v0, 8
    move $a0, $t3
    li $a1, 64
    syscall

    # 5) Inserisco il cognome
    li $v0, 4
    la $a0, msgCognome
    syscall

    li $v0, 8
    move $a0, $t4
    li $a1, 64
    syscall

    # 6) Inserisco l'età
richiediEtaUtente:

    li $v0, 4
    la $a0, msgEta
    syscall

    li $v0, 5
    syscall

    blez $v0, etaUtenteNonValida # Controllo età, da 1 a 120 anni.
    li $t2, 120
    bgt $v0, $t2, etaUtenteNonValida

    # 7) Salvataggio dei record
    lw $t0, numUtenti
    addi $t2, $t0, 1
    sw $t2, 0($t1) # ID
    sw $t3, 4($t1) # Indirizzo nome
    sw $t4, 8($t1) # Indirizzo cognome
    sw $v0, 12($t1) # Eta'
    li $t2, 1 # Utente attivo
    sw $t2, 16($t1)
    sw $zero, 20($t1) # Prestiti attuali = 0

    # 8) Aggiornamento Contatore
    addi $t0, $t0, 1
    sw $t0, numUtenti

    # 9) MEssaggio di conferma
    li $v0, 4
    la $a0, msgUtenteInserito
    syscall

    li $v0, 1
    move $a0, $t0
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra

# GESTIONE ERRORI
etaUtenteNonValida:

    li $v0, 4
    la $a0, msgEtaNo
    syscall

    j richiediEtaUtente

databaseUtentiPieno:

    li $v0, 4
    la $a0, msgUtentiPieno
    syscall

    jr $ra