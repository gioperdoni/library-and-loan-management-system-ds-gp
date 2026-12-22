
.data
# =====================================================
# MESSAGGI PRESTITO LIBRO
# =====================================================

msgNomeUtente: .asciiz "\nInserisci il nome dell'utente: "
msgCognomeUtente: .asciiz "Inserisci il cognome dell'utente: "
msgUtenteNonTrovato: .asciiz "\nUtente non trovato.\n"

msgIDLibroPrestito: .asciiz "\nInserisci l'ID del libro da prestare: "
msgLibroNonTrovatoPrestito: .asciiz "\nLibro non trovato.\n"
msgLibroNonDisponibile: .asciiz "\nNon ci sono copie disponibili di questo libro.\n"

msgDataPrestito: .asciiz "\nInserisci la data del prestito (GGMMAAAA): "
msgDataRestituzione: .asciiz "Inserisci la data di restituzione prevista (GGMMAAAA): "
msgDataNonValida: .asciiz "Data non valida: deve essere un numero positivo (GGMMAAAA).\n"

msgPrestitoCreato: .asciiz "\nPrestito registrato correttamente!\n"
msgDatabasePrestitiPieno: .asciiz "\nDatabase dei prestiti pieno.\n"

# Buffer per nome e cognome
bufferNome: .space 64
bufferCognome: .space 64

.text

# =====================================================
# PROCEDURA: PrestitoLibro
#
# Cerca un utente tramite nome e cognome.
# Cerca un libro tramite ID.
# Crea un nuovo record nel database prestiti.
#
# Struttura prestito (24 byte):
# 0  = ID prestito
# 4  = ID utente
# 8  = ID libro
# 12 = Data prestito (AAAAMMGG)
# 16 = Data restituzione (AAAAMMGG)
# 20 = Returned (0 = non restituito)
#
# Registri salvati:
# $s0 = ID utente
# $s1 = ID libro
# $s2 = indirizzo record utente
# $s3 = indirizzo record libro
# $s4 = indirizzo nuovo record prestito
# $s5 = ID nuovo prestito
# =====================================================

PrestitoLibro:

    # Salvataggio registri e indirizzo di ritorno
    addi $sp, $sp, -28
    sw $ra, 24($sp)
    sw $s0, 20($sp)
    sw $s1, 16($sp)
    sw $s2, 12($sp)
    sw $s3, 8($sp)
    sw $s4, 4($sp)
    sw $s5, 0($sp)


# =====================================================
# 1. RICERCA UTENTE PER NOME E COGNOME
# =====================================================

    # Richiesta nome
    li $v0, 4
    la $a0, msgNomeUtente
    syscall

    li $v0, 8
    la $a0, bufferNome
    li $a1, 64
    syscall

    # Richiesta cognome
    li $v0, 4
    la $a0, msgCognomeUtente
    syscall

    li $v0, 8
    la $a0, bufferCognome
    li $a1, 64
    syscall

    # Inizializzazione ricerca utenti
    lw $t0, numUtenti
    la $t1, utenti
    li $t2, 0

cicloRicercaUtente:

    # Controllo fine database
    beq $t2, $t0, utenteNonTrovato

    # Controllo che l'utente sia attivo
    lw $t3, 16($t1)
    beqz $t3, prestitoProssimoUtente

    # Confronto nome
    la $a0, bufferNome
    lw $a1, 4($t1)
    jal confrontaStringhe

    # Se il nome non coincide, passo al prossimo
    beqz $v0, prestitoProssimoUtente

    # Confronto cognome
    la $a0, bufferCognome
    lw $a1, 8($t1)
    jal confrontaStringhe

    # Se il cognome non coincide, passo al prossimo
    beqz $v0, prestitoProssimoUtente

    # Utente trovato: salvo indirizzo e ID
    move $s2, $t1
    lw $s0, 0($t1)

    j utenteTrovato


prestitoProssimoUtente:

    # Ogni utente occupa 24 byte
    addi $t1, $t1, 24
    addi $t2, $t2, 1

    j cicloRicercaUtente


utenteNonTrovato:

    li $v0, 4
    la $a0, msgUtenteNonTrovato
    syscall

    j finePrestito


utenteTrovato:


# =====================================================
# 2. RICERCA LIBRO PER ID
# =====================================================

    li $v0, 4
    la $a0, msgIDLibroPrestito
    syscall

    li $v0, 5
    syscall

    # ID libro inserito
    move $t3, $v0

    # Gli ID devono essere positivi
    blez $t3, libroNonTrovatoPrestito

    # Inizializzazione ricerca libri
    lw $t0, numLibri
    la $t1, libri
    li $t2, 0

cicloRicercaLibroPrestito:

    beq $t2, $t0, libroNonTrovatoPrestito

    # Confronto ID
    lw $t4, 0($t1)
    beq $t4, $t3, controlloLibroPrestito

    # Passaggio al prossimo libro
    addi $t1, $t1, 32
    addi $t2, $t2, 1

    j cicloRicercaLibroPrestito


controlloLibroPrestito:

    # Controllo libro attivo
    lw $t4, 28($t1)
    beqz $t4, libroNonTrovatoPrestito

    # Controllo copie disponibili
    lw $t4, 24($t1)
    blez $t4, libroNonDisponibile

    # Libro trovato e disponibile
    move $s3, $t1
    lw $s1, 0($t1)

    j libroTrovatoPrestito


libroNonTrovatoPrestito:

    li $v0, 4
    la $a0, msgLibroNonTrovatoPrestito
    syscall

    j finePrestito


libroNonDisponibile:

    li $v0, 4
    la $a0, msgLibroNonDisponibile
    syscall

    j finePrestito


libroTrovatoPrestito:


# =====================================================
# 3. CONTROLLO CAPACITA' DATABASE PRESTITI
# =====================================================

    lw $t0, numPrestiti

    li $t1, MAX_PRESTITI

    bge $t0, $t1, databasePrestitiPieno


# =====================================================
# 4. GENERAZIONE NUOVO ID PRESTITO
# =====================================================

    # ID progressivo: numero prestiti + 1
    addi $s5, $t0, 1


# =====================================================
# 5. RICHIESTA DATA PRESTITO
# =====================================================

richiestaDataPrestito:

    li $v0, 4
    la $a0, msgDataPrestito
    syscall

    li $v0, 5
    syscall

    # La data deve essere positiva: scarta 0, i negativi e il -1
    # restituito dal gestore delle eccezioni se l'input non e' un numero
    blez $v0, dataPrestitoNonValida

    # Salvataggio data prestito
    move $t6, $v0


# =====================================================
# 6. RICHIESTA DATA RESTITUZIONE
# =====================================================

richiestaDataRestituzione:

    li $v0, 4
    la $a0, msgDataRestituzione
    syscall

    li $v0, 5
    syscall

    # Stesso controllo della data di prestito
    blez $v0, dataRestituzioneNonValida

    # Salvataggio data restituzione
    move $t7, $v0


# =====================================================
# 7. INSERIMENTO NUOVO RECORD NEL DATABASE
# =====================================================

    # Calcolo indirizzo del nuovo record:
    # prestiti + (numPrestiti * 24)

    lw $t0, numPrestiti

    mul $t1, $t0, 24

    la $s4, prestiti
    add $s4, $s4, $t1

    # Campo 0: ID prestito
    sw $s5, 0($s4)

    # Campo 1: ID utente
    sw $s0, 4($s4)

    # Campo 2: ID libro
    sw $s1, 8($s4)

    # Campo 3: Data prestito
    sw $t6, 12($s4)

    # Campo 4: Data restituzione
    sw $t7, 16($s4)

    # Campo 5: Returned = 0
    sw $zero, 20($s4)


# =====================================================
# 8. AGGIORNAMENTO DATABASE
# =====================================================

    # Incremento numero prestiti attuali dell'utente
    lw $t0, 20($s2)
    addi $t0, $t0, 1
    sw $t0, 20($s2)

    # Decremento copie disponibili del libro
    lw $t0, 24($s3)
    addi $t0, $t0, -1
    sw $t0, 24($s3)

    # Incremento numero record presenti
    lw $t0, numPrestiti
    addi $t0, $t0, 1
    sw $t0, numPrestiti

    # Messaggio di conferma
    li $v0, 4
    la $a0, msgPrestitoCreato
    syscall

    j finePrestito


# Date non valide: messaggio e nuova richiesta della stessa data
dataPrestitoNonValida:

    li $v0, 4
    la $a0, msgDataNonValida
    syscall

    j richiestaDataPrestito


dataRestituzioneNonValida:

    li $v0, 4
    la $a0, msgDataNonValida
    syscall

    j richiestaDataRestituzione


databasePrestitiPieno:

    li $v0, 4
    la $a0, msgDatabasePrestitiPieno
    syscall


# =====================================================
# 9. RIPRISTINO REGISTRI E RITORNO AL MENU
# =====================================================

finePrestito:

    lw $s5, 0($sp)
    lw $s4, 4($sp)
    lw $s3, 8($sp)
    lw $s2, 12($sp)
    lw $s1, 16($sp)
    lw $s0, 20($sp)
    lw $ra, 24($sp)

    addi $sp, $sp, 28

    jr $ra


# =====================================================
# PROCEDURA DI CONFRONTO STRINGHE
#
# Input:
# $a0 = indirizzo prima stringa
# $a1 = indirizzo seconda stringa
#
# Output:
# $v0 = 1 se le stringhe coincidono
# $v0 = 0 se le stringhe sono differenti
#
# Il carattere newline (10), inserito dalla syscall 8,
# viene considerato come terminatore della stringa.
# =====================================================

confrontaStringhe:

prestitoCicloConfronto:

    lb $t8, 0($a0)
    lb $t9, 0($a1)

    # Se il primo carattere è newline, lo trasformiamo in zero
    li $v1, 10
    beq $t8, $v1, prestitoNewlinePrima

    j prestitoControlloCaratteri


prestitoNewlinePrima:

    li $t8, 0


prestitoControlloCaratteri:

    # Confronto caratteri
    bne $t8, $t9, prestitoStringheDiverse

    # Entrambi i caratteri sono terminatori
    beqz $t8, prestitoStringheUguali

    # Avanzamento di un carattere
    addi $a0, $a0, 1
    addi $a1, $a1, 1

    j prestitoCicloConfronto


prestitoStringheUguali:

    li $v0, 1
    jr $ra


prestitoStringheDiverse:

    li $v0, 0
    jr $ra
