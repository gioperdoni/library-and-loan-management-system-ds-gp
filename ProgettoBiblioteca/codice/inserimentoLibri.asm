
# =====================================================
# INSERIMENTO NUOVO LIBRO
# =====================================================

inserisciLibro:

    # -----------------------------------------
    # 1. Verifica spazio disponibile
    # -----------------------------------------

    lw $t0, numLibri
    li $t1, MAX_LIBRI

    bge $t0, $t1, databasePieno

    # -----------------------------------------
    # 2. Calcolo posizione nuovo record
    # -----------------------------------------

    sll $t2, $t0, 5          # Indice * 32
    la $t3, libri
    add $t3, $t3, $t2

    # -----------------------------------------
    # 3. Generazione nuovo ID
    # -----------------------------------------

    addi $t4, $t0, 1
    sw $t4, 0($t3)

    # -----------------------------------------
    # 4. Calcolo posizione stringhe
    # -----------------------------------------

    sll $t5, $t0, 6          # Indice * 64

    la $t6, poolTitoli
    add $t6, $t6, $t5

    la $t7, poolAutori
    add $t7, $t7, $t5

    la $t8, poolCategorie
    add $t8, $t8, $t5

    # -----------------------------------------
    # 5. Inserimento titolo
    # -----------------------------------------

    li $v0, 4
    la $a0, messaggioTitolo
    syscall

    li $v0, 8
    move $a0, $t6
    li $a1, 64
    syscall

    sw $t6, 4($t3)

    # -----------------------------------------
    # 6. Inserimento autore
    # -----------------------------------------

    li $v0, 4
    la $a0, messaggioAutore
    syscall

    li $v0, 8
    move $a0, $t7
    li $a1, 64
    syscall

    sw $t7, 8($t3)

    # -----------------------------------------
    # 7. Inserimento anno
    # -----------------------------------------

richiediAnno:

    li $v0, 4
    la $a0, messaggioAnno
    syscall

    li $v0, 5
    syscall

    blt $v0, 1, annoNonValido
    bgt $v0, 2100, annoNonValido

    sw $v0, 12($t3)
    j richiediCategoria


annoNonValido:

    li $v0, 4
    la $a0, messaggioAnnoNo
    syscall

    j richiediAnno

    # -----------------------------------------
    # 8. Inserimento categoria
    # -----------------------------------------

richiediCategoria:

    li $v0, 4
    la $a0, messaggioCategoria
    syscall

    li $v0, 8
    move $a0, $t8
    li $a1, 64
    syscall

    sw $t8, 16($t3)

    # -----------------------------------------
    # 9. Inserimento numero copie
    # -----------------------------------------

richiediCopie:

    li $v0, 4
    la $a0, messaggioCopie
    syscall

    li $v0, 5
    syscall

    blez $v0, copieNonValide

    sw $v0, 20($t3)          # Copie totali
    sw $v0, 24($t3)          # Copie disponibili

    li $t9, 1
    sw $t9, 28($t3)          # Libro attivo

    # -----------------------------------------
    # 10. Aggiornamento database
    # -----------------------------------------

    lw $t0, numLibri
    addi $t0, $t0, 1
    sw $t0, numLibri

    # -----------------------------------------
    # 11. Conferma inserimento
    # -----------------------------------------

    li $v0, 4
    la $a0, messaggioInserito
    syscall

    lw $a0, 0($t3)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra


copieNonValide:

    li $v0, 4
    la $a0, messaggioCopieNo
    syscall

    j richiediCopie


# =====================================================
# DATABASE PIENO
# =====================================================

databasePieno:

    li $v0, 4
    la $a0, messaggioPieno
    syscall

    jr $ra
