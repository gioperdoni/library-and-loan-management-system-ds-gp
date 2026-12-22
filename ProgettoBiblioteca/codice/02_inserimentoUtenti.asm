# METODO 2
.text

# =====================================================
# PROCEDURA: INSERIMENTO NUOVO UTENTE
# =====================================================

inserisciUtente:

    # -------------------------------------------------
    # 1. CONTROLLO DATABASE PIENO
    # -------------------------------------------------

    lw $t0, numUtenti

    li $t1, MAX_UTENTI
    bge $t0, $t1, databaseUtentiPieno

    # -------------------------------------------------
    # 2. CALCOLO POSIZIONE NEL DATABASE
    # -------------------------------------------------

    # Ogni record occupa 24 byte.
    # Indirizzo = utenti + (numUtenti * 24)

    la $t1, utenti

    sll $t2, $t0, 4       # indice * 16
    sll $t3, $t0, 3       # indice * 8
    add $t2, $t2, $t3     # indice * 24

    add $t1, $t1, $t2    # indirizzo record

    # -------------------------------------------------
    # 3. CALCOLO POSIZIONE NEI POOL
    # -------------------------------------------------

    # Ogni nome/cognome occupa 64 byte.

    sll $t2, $t0, 6

    la $t3, poolNomi
    add $t3, $t3, $t2

    la $t4, poolCognomi
    add $t4, $t4, $t2

    # -------------------------------------------------
    # 4. INSERIMENTO NOME
    # -------------------------------------------------

    li $v0, 4
    la $a0, messaggioNome
    syscall

    li $v0, 8
    move $a0, $t3
    li $a1, 64
    syscall

    # -------------------------------------------------
    # 5. INSERIMENTO COGNOME
    # -------------------------------------------------

    li $v0, 4
    la $a0, messaggioCognome
    syscall

    li $v0, 8
    move $a0, $t4
    li $a1, 64
    syscall

    # -------------------------------------------------
    # 6. INSERIMENTO ETA'
    # -------------------------------------------------

richiediEtaUtente:

    li $v0, 4
    la $a0, messaggioEta
    syscall

    li $v0, 5
    syscall

    # Controllo eta: da 1 a 120 anni.

    blez $v0, etaUtenteNonValida

    li $t2, 120
    bgt $v0, $t2, etaUtenteNonValida

    # -------------------------------------------------
    # 7. SALVATAGGIO RECORD
    # -------------------------------------------------

    # ID = numUtenti + 1

    lw $t0, numUtenti
    addi $t2, $t0, 1

    sw $t2, 0($t1)

    # Indirizzo nome
    sw $t3, 4($t1)

    # Indirizzo cognome
    sw $t4, 8($t1)

    # Eta'
    sw $v0, 12($t1)

    # Utente attivo
    li $t2, 1
    sw $t2, 16($t1)

    # Prestiti attuali = 0
    sw $zero, 20($t1)

    # -------------------------------------------------
    # 8. AGGIORNAMENTO CONTATORE
    # -------------------------------------------------

    addi $t0, $t0, 1
    sw $t0, numUtenti

    # -------------------------------------------------
    # 9. MESSAGGIO DI CONFERMA
    # -------------------------------------------------

    li $v0, 4
    la $a0, messaggioUtenteInserito
    syscall

    li $v0, 1
    move $a0, $t0
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra


# =====================================================
# GESTIONE ERRORI
# =====================================================

etaUtenteNonValida:

    li $v0, 4
    la $a0, messaggioEtaNo
    syscall

    j richiediEtaUtente


databaseUtentiPieno:

    li $v0, 4
    la $a0, messaggioUtentiPieno
    syscall

    jr $ra
