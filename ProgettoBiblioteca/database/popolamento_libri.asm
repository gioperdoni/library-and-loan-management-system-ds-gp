.text
# =====================================================
# POPOLAMENTO DATABASE LIBRI
# Copia i 20 libri predefiniti nel database attivo
# =====================================================

popolaLibri:

    # Evita di caricare nuovamente i dati
    lw $t0, numLibri
    bnez $t0, ritornaPopolamentoLibri

    # Indirizzi di partenza
    la $t1, libriPredefiniti
    la $t2, libri

    # Numero di record da copiare
    li $t3, 20

cicloPopolamentoLibri:

    beqz $t3, fineCopiaLibri

    # Ogni record contiene 8 parole (32 byte)
    li $t4, 8

copiaRecordLibro:

    lw $t5, 0($t1)
    sw $t5, 0($t2)

    addi $t1, $t1, 4
    addi $t2, $t2, 4

    addi $t4, $t4, -1
    bnez $t4, copiaRecordLibro

    addi $t3, $t3, -1
    j cicloPopolamentoLibri

fineCopiaLibri:

    # Aggiornamento contatore
    li $t0, 20
    sw $t0, numLibri

ritornaPopolamentoLibri:
    jr $ra