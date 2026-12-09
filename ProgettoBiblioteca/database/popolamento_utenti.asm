.text
# =====================================================
# POPOLAMENTO DATABASE UTENTI
# =====================================================

popolaUtenti:

    # Evita un secondo popolamento
    lw $t0, numUtenti
    bnez $t0, finePopolamentoUtenti

    # Indirizzi iniziali
    la $t1, utentiPredefiniti
    la $t2, utenti

    # Numero utenti da copiare
    li $t3, 20

cicloPopolamentoUtenti:

    beqz $t3, finePopolamentoUtenti

    # Ogni utente contiene 6 parole
    li $t4, 6

copiaRecordUtente:

    lw $t5, 0($t1)
    sw $t5, 0($t2)

    addi $t1, $t1, 4
    addi $t2, $t2, 4

    addi $t4, $t4, -1
    bnez $t4, copiaRecordUtente

    addi $t3, $t3, -1
    j cicloPopolamentoUtenti

finePopolamentoUtenti:

    li $t0, 20
    sw $t0, numUtenti

    jr $ra
