
.data

# =====================================================
# MESSAGGI RESTITUZIONE LIBRO
# =====================================================

msgIDLibroRestituzione: .asciiz "\nInserisci l'ID del libro da restituire: "
msgNomeUtenteRestituzione: .asciiz "Inserisci il nome dell'utente: "
msgCognomeUtenteRestituzione: .asciiz "Inserisci il cognome dell'utente: "

msgLibroNonTrovatoRestituzione: .asciiz "\nLibro non trovato.\n"
msgUtenteNonTrovatoRestituzione: .asciiz "\nUtente non trovato.\n"
msgPrestitoNonTrovato: .asciiz "\nNon risulta alcun prestito attivo per questo utente e questo libro.\n"
msgRestituzioneCompletata: .asciiz "\nRestituzione registrata correttamente!\n"

bufferNomeRestituzione: .space 64
bufferCognomeRestituzione: .space 64


.text

# =====================================================
# PROCEDURA: restituisciLibro
#
# Permette di registrare la restituzione di un libro.
#
# 1. Cerca il libro tramite ID.
# 2. Cerca l'utente tramite nome e cognome.
# 3. Cerca il prestito ancora aperto corrispondente.
# 4. Aggiorna i contatori di utente e libro.
# 5. Imposta il flag returned a 1.
# =====================================================

restituisciLibro:

    # Salvataggio dei registri utilizzati
    addi $sp, $sp, -32
    sw $ra, 28($sp)
    sw $s0, 24($sp)
    sw $s1, 20($sp)
    sw $s2, 16($sp)
    sw $s3, 12($sp)
    sw $s4, 8($sp)
    sw $s5, 4($sp)

    # Registri utilizzati:
    # $s0 = ID libro
    # $s1 = ID utente
    # $s2 = indirizzo record libro
    # $s3 = indirizzo record utente
    # $s4 = indirizzo record prestito
    # $s5 = indice del ciclo

    # =================================================
    # 1. RICERCA DEL LIBRO TRAMITE ID
    # =================================================

    li $v0, 4
    la $a0, msgIDLibroRestituzione
    syscall

    li $v0, 5
    syscall
    move $s0, $v0

    # Controllo validità ID
    blez $s0, restituzioneLibroNonTrovato

    la $t0, libri
    lw $t1, numLibri
    li $t2, 0

cicloRicercaLibroRestituzione:

    bge $t2, $t1, restituzioneLibroNonTrovato

    # Controllo ID
    lw $t3, 0($t0)
    beq $t3, $s0, controlloLibroAttivoRestituzione

    # Passaggio al record successivo (32 byte)
    addi $t0, $t0, 32
    addi $t2, $t2, 1
    j cicloRicercaLibroRestituzione

controlloLibroAttivoRestituzione:

    # Verifica che il libro sia attivo
    lw $t3, 28($t0)
    beqz $t3, restituzioneLibroNonTrovato

    # Salvataggio indirizzo record libro
    move $s2, $t0


    # =================================================
    # 2. RICERCA DELL'UTENTE TRAMITE NOME E COGNOME
    # =================================================

    # Acquisizione nome
    li $v0, 4
    la $a0, msgNomeUtenteRestituzione
    syscall

    li $v0, 8
    la $a0, bufferNomeRestituzione
    li $a1, 64
    syscall

    # Acquisizione cognome
    li $v0, 4
    la $a0, msgCognomeUtenteRestituzione
    syscall

    li $v0, 8
    la $a0, bufferCognomeRestituzione
    li $a1, 64
    syscall

    # Inizio ricerca utenti
    la $t0, utenti
    lw $t1, numUtenti
    li $t2, 0

cicloRicercaUtenteRestituzione:

    bge $t2, $t1, restituzioneUtenteNonTrovato

    # Controllo che l'utente sia attivo
    lw $t3, 16($t0)
    beqz $t3, prossimoUtenteRestituzione

    # Confronto nome
    la $a0, bufferNomeRestituzione
    lw $a1, 4($t0)
    jal confrontaStringhe

    # Se il nome non corrisponde, passo al prossimo utente
    beqz $v0, prossimoUtenteRestituzione

    # Confronto cognome
    la $a0, bufferCognomeRestituzione
    lw $a1, 8($t0)
    jal confrontaStringhe

    # Se il cognome non corrisponde, passo al prossimo utente
    beqz $v0, prossimoUtenteRestituzione

    # Utente trovato: salvo indirizzo e ID
    move $s3, $t0
    lw $s1, 0($t0)

    j ricercaPrestitoRestituzione

prossimoUtenteRestituzione:

    # Passaggio al record utente successivo (24 byte)
    addi $t0, $t0, 24
    addi $t2, $t2, 1
    j cicloRicercaUtenteRestituzione


    # =================================================
    # 3. RICERCA DEL PRESTITO ANCORA APERTO
    # =================================================

ricercaPrestitoRestituzione:

    la $t0, prestiti
    lw $t1, numPrestiti
    li $t2, 0

cicloRicercaPrestitoRestituzione:

    bge $t2, $t1, restituzionePrestitoNonTrovato

    # Controllo ID utente
    lw $t3, 4($t0)
    bne $t3, $s1, prossimoPrestitoRestituzione

    # Controllo ID libro
    lw $t3, 8($t0)
    bne $t3, $s0, prossimoPrestitoRestituzione

    # Controllo flag restituzione
    # 0 = prestito ancora aperto
    # 1 = libro già restituito

    lw $t3, 20($t0)
    bnez $t3, prossimoPrestitoRestituzione

    # Prestito trovato
    move $s4, $t0

    j aggiornaRestituzione


prossimoPrestitoRestituzione:

    # Passaggio al record prestito successivo (24 byte)
    addi $t0, $t0, 24
    addi $t2, $t2, 1
    j cicloRicercaPrestitoRestituzione


    # =================================================
    # 4. AGGIORNAMENTO DEI CONTATORI E DEL FLAG
    # =================================================

aggiornaRestituzione:

    # Decremento numero prestiti attuali dell'utente
    lw $t0, 20($s3)
    addi $t0, $t0, -1
    sw $t0, 20($s3)

    # Incremento copie disponibili del libro
    lw $t0, 24($s2)
    addi $t0, $t0, 1
    sw $t0, 24($s2)

    # Imposto il flag returned a 1
    # 1 = libro restituito
    li $t0, 1
    sw $t0, 20($s4)

    # Messaggio di conferma
    li $v0, 4
    la $a0, msgRestituzioneCompletata
    syscall

    j fineRestituzioneLibro


    # =================================================
    # 5. GESTIONE ERRORI
    # =================================================

restituzioneLibroNonTrovato:

    li $v0, 4
    la $a0, msgLibroNonTrovatoRestituzione
    syscall

    j fineRestituzioneLibro


restituzioneUtenteNonTrovato:

    li $v0, 4
    la $a0, msgUtenteNonTrovatoRestituzione
    syscall

    j fineRestituzioneLibro


restituzionePrestitoNonTrovato:

    li $v0, 4
    la $a0, msgPrestitoNonTrovato
    syscall


    # =================================================
    # 6. RIPRISTINO REGISTRI E RITORNO
    # =================================================

fineRestituzioneLibro:

    lw $s5, 4($sp)
    lw $s4, 8($sp)
    lw $s3, 12($sp)
    lw $s2, 16($sp)
    lw $s1, 20($sp)
    lw $s0, 24($sp)
    lw $ra, 28($sp)

    addi $sp, $sp, 32

    jr $ra
