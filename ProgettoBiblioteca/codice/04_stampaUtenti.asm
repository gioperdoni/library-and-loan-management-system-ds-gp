
.text

# =====================================================
# PROCEDURA: STAMPA TUTTI GLI UTENTI
# =====================================================

stampaTuttiUtenti:

    # Stampa intestazione

    li $v0, 4
    la $a0, msglblTitoloUtenti
    syscall

    # Controlla se il database e' vuoto

    lw $t0, numUtenti
    beqz $t0, nessunUtente

    # Indirizzo iniziale del database

    la $t1, utenti

    # Indice del ciclo

    li $t2, 0

cicloStampaUtenti:

    beq $t2, $t0, fineStampaUtenti

    # Controlla se l'utente e' attivo
    # Offset 16 = active flag

    lw $t3, 16($t1)
    beqz $t3, prossimoUtente

    # ---------------------------------------------
    # STAMPA ID
    # ---------------------------------------------

    li $v0, 4
    la $a0, msglblID
    syscall

    lw $a0, 0($t1)
    li $v0, 1
    syscall

    # ---------------------------------------------
    # STAMPA NOME
    # ---------------------------------------------

    li $v0, 4
    la $a0, msglblNome
    syscall

    lw $a0, 4($t1)
    li $v0, 4
    syscall

    # ---------------------------------------------
    # STAMPA COGNOME
    # ---------------------------------------------

    li $v0, 4
    la $a0, msglblCognome
    syscall

    lw $a0, 8($t1)
    li $v0, 4
    syscall

    # ---------------------------------------------
    # STAMPA ETA'
    # ---------------------------------------------

    li $v0, 4
    la $a0, msglblEta
    syscall

    lw $a0, 12($t1)
    li $v0, 1
    syscall

    # ---------------------------------------------
    # STAMPA PRESTITI ATTUALI
    # ---------------------------------------------

    li $v0, 4
    la $a0, msglblPrestitiAttuali
    syscall

    lw $a0, 20($t1)
    li $v0, 1
    syscall

    # Nuova riga

    li $v0, 4
    la $a0, nuovaRiga
    syscall

prossimoUtente:

    # Passa al record successivo (24 byte)

    addi $t1, $t1, 24
    addi $t2, $t2, 1

    j cicloStampaUtenti


# =====================================================
# GESTIONE DATABASE VUOTO
# =====================================================

nessunUtente:

    li $v0, 4
    la $a0, messaggioNessunUtente
    syscall

    jr $ra


# =====================================================
# FINE PROCEDURA
# =====================================================

fineStampaUtenti:

    jr $ra
