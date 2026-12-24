
# Dati della ricerca utente per ID (punto 8)

.data
messaggioRichiestaIDUtente: .asciiz "\nInserisci l'ID dell'utente da cercare: "
messaggioIDUtenteNo:        .asciiz "ID non valido (deve essere maggiore di 0).\n"
messaggioUtenteNonTrovato:  .asciiz "\nNessun utente trovato con ID: "
messaggioUtenteEliminato:   .asciiz "\nL'utente cercato e' stato eliminato.\n"
titoloUtenteTrovato:        .asciiz "\n========== UTENTE TROVATO ==========\n"

.text
# Ricerca utente per ID

# Chiede all'utente un ID, scorre il database utenti record per record e, se trova un utente
# attivo con quell'ID, ne stampa tutti i campi. Stessa logica di cercaLibroPerID,
# ma i record utente occupano 24 byte e l'active flag e' all'offset 16.

# Registri in uso:
# $t0 = numero di utenti presenti (numUtenti)
# $t1 = indirizzo del record corrente
# $t2 = indice del ciclo
# $t3 = ID cercato
# $t4 = ID del record corrente / active flag

cercaUtentePerID:
    # Salvataggio di $ra sullo stack (stampaRecordUtente con jal sovrascrive $ra)
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Controllo se il database e vuoto
    lw $t0, numUtenti
    beqz $t0, ricercaUtenteDatabaseVuoto

# Lettura dell'ID da cercare
richiediIDUtente:
    li $v0, 4
    la $a0, messaggioRichiestaIDUtente
    syscall

    li $v0, 5
    syscall

    # Gli ID partono da 1: un valore <= 0 non e' valido
    blez $v0, idUtenteNonValido

    move $t3, $v0            # $t3 = ID cercato

    # Ricerca sequenziale nel database
    la $t1, utenti           # Primo record
    li $t2, 0                # Indice = 0

cicloCercaUtenteID:
    # Se abbiamo controllato tutti gli utenti, non c'e'
    beq $t2, $t0, utenteIDNonTrovato

    # Confronta l'ID del record (offset 0) con quello cercato
    lw $t4, 0($t1)
    beq $t4, $t3, utenteIDTrovato

    # Passa al prossimo record (24 byte)
    addi $t1, $t1, 24
    addi $t2, $t2, 1

    j cicloCercaUtenteID

# Utente trovato
utenteIDTrovato:
    # Controlla se l'utente e' attivo (offset 16)
    lw $t4, 16($t1)
    beqz $t4, utenteEliminato

    li $v0, 4
    la $a0, titoloUtenteTrovato
    syscall

    # Stampa il record: $a0 = indirizzo del record
    move $a0, $t1
    jal stampaRecordUtente

    j fineRicercaUtente

# Gestione casi particolari ed eccezioni
idUtenteNonValido:
    li $v0, 4
    la $a0, messaggioIDUtenteNo
    syscall

    j richiediIDUtente

utenteIDNonTrovato:
    li $v0, 4
    la $a0, messaggioUtenteNonTrovato
    syscall

    li $v0, 1
    move $a0, $t3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineRicercaUtente

utenteEliminato:
    li $v0, 4
    la $a0, messaggioUtenteEliminato
    syscall

    j fineRicercaUtente

ricercaUtenteDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunUtente
    syscall

# Ripristino $ra e ritorno
fineRicercaUtente:
    lw $ra, 0($sp)
    addi $sp, $sp, 4

    jr $ra


# Procedura che stampa un solo utente
# Input: $a0 = indirizzo del record da stampare

# Separata per poterla riutilizzare in altri punti (es. prestiti di un utente)
# Usa solo $t5 e non chiama altre procedure: non salviamo nulla sullo stack

stampaRecordUtente:
    # Copia l'indirizzo del record: $a0 serve alle syscall
    move $t5, $a0

    # Stampa ID (offset 0)
    li $v0, 4
    la $a0, msglblID
    syscall

    lw $a0, 0($t5)
    li $v0, 1
    syscall

    # Stampa nome (offset 4, indirizzo della stringa)
    li $v0, 4
    la $a0, msglblNome
    syscall

    lw $a0, 4($t5)
    li $v0, 4
    syscall

    # Stampa cognome (offset 8, indirizzo della stringa)
    li $v0, 4
    la $a0, msglblCognome
    syscall

    lw $a0, 8($t5)
    li $v0, 4
    syscall

    # Stampa eta' (offset 12)
    li $v0, 4
    la $a0, msglblEta
    syscall

    lw $a0, 12($t5)
    li $v0, 1
    syscall

    # Stampa prestiti attuali (offset 20)
    li $v0, 4
    la $a0, msglblPrestitiAttuali
    syscall

    lw $a0, 20($t5)
    li $v0, 1
    syscall

    # Vai a capo
    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra
