.text
# =====================================================
# POPOLAMENTO DATABASE PRESTITI
# =====================================================

popolaPrestiti:

    # Evita un secondo popolamento
    lw $t0, numPrestiti
    bnez $t0, finePopolamentoPrestiti

    # Indirizzi iniziali
    la $t1, prestitiPredefiniti
    la $t2, prestiti

    # Numero prestiti da copiare
    li $t3, 20

cicloPopolamentoPrestiti:

    beqz $t3, finePopolamentoPrestiti

    # Ogni prestito contiene 6 parole
    li $t4, 6

copiaRecordPrestito:

    lw $t5, 0($t1)
    sw $t5, 0($t2)

    addi $t1, $t1, 4
    addi $t2, $t2, 4

    addi $t4, $t4, -1
    bnez $t4, copiaRecordPrestito

    addi $t3, $t3, -1
    j cicloPopolamentoPrestiti

finePopolamentoPrestiti:

    li $t0, 20
    sw $t0, numPrestiti

    jr $ra
