.text
# =====================================================
# POPOLAMENTO DATABASE LIBRI
# Copia i 20 libri predefiniti nel database attivo
# =====================================================

popolaLibri:

    # Serve a evitare di caricare nuovamente i dati predefiniti.
    lw $t0, numLibri #legge il numero di libri attualmente presenti.
    bnez $t0, ritornaPopolamentoLibri #Se numLibri e diverso da zero, il programma salta direttamente alla fine.

    # Indirizzi di partenza
    la $t1, libriPredefiniti #$t1: indirizzo del primo record predefinito.
    la $t2, libri #$t2: indirizzo del primo spazio del database attivo.

    # Numero di record da copiare
    li $t3, 20 #Hai 20 libri da copiare.

cicloPopolamentoLibri:

    beqz $t3, fineCopiaLibri #Ogni record contiene 8 parole, ciascuna da 4 byte. (32 byte) Quindi devi copiare 8 parole per ogni libro.
    li $t4, 8

copiaRecordLibro:

    lw $t5, 0($t1) #legge una parola dalla memoria sorgente.
    sw $t5, 0($t2) #scrive quella parola nella memoria destinazione.

    addi $t1, $t1, 4 #Entrambi gli indirizzi avanzano di 4 byte.
    addi $t2, $t2, 4

    addi $t4, $t4, -1 #Diminuisce il contatore delle parole da copiare.
    bnez $t4, copiaRecordLibro #Se non ha ancora copiato 8 parole, ripete.

    addi $t3, $t3, -1 #Diminuisce il numero di libri rimanenti e ricomincia.
    j cicloPopolamentoLibri

fineCopiaLibri:

    # Aggiornamento contatore
    li $t0, 20 #Comunica al programma che nel database sono presenti 20 libri.
    sw $t0, numLibri

ritornaPopolamentoLibri: #Ritorna alla procedura chiamante.
    jr $ra