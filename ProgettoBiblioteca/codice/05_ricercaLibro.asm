
# MESSAGGI DELLA RICERCA LIBRO PER ID
# (si possono spostare in database/messaggi.asm)

.data

messaggioRichiestaIDLibro: .asciiz "\nInserisci l'ID del libro da cercare: "
messaggioIDLibroNo:        .asciiz "ID non valido (deve essere maggiore di 0).\n"
messaggioLibroNonTrovato:  .asciiz "\nNessun libro trovato con ID: "
messaggioLibroEliminato:   .asciiz "\nIl libro cercato e' stato eliminato.\n"
titoloLibroTrovato:        .asciiz "\n========== LIBRO TROVATO ==========\n"

.text
# Ricerca libro per ID

# Chiede all'utente un ID, scorre il database libri record per record e, se trova un libro attivo con
# quell'ID, ne stampa tutti i campi.

# Registri in uso:
# $t0 = numero di libri presenti (numLibri)
# $t1 = indirizzo del record corrente
# $t2 = indice del ciclo
# $t3 = ID cercato
# $t4 = ID del record corrente / active flag


cercaLibroPerID:
    # Salvataggio di $ra sullo stack
    # La procedura chiama stampaRecordLibro con jal, che sovrascrive $ra: lo salviamo per poter tornare al menu alla fine
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Controllo se il database e vuoto
    lw $t0, numLibri
    beqz $t0, ricercaDatabaseVuoto
    
# Lettura dell'ID da cercare
richiediIDLibro:
    li $v0, 4
    la $a0, messaggioRichiestaIDLibro
    syscall

    li $v0, 5
    syscall

    # Gli ID partono da 1: un valore <= 0 non e' valido
    blez $v0, idLibroNonValido

    move $t3, $v0            # $t3 = ID cercato

    # Ricerca sequenziale nel database
    la $t1, libri            # Primo record
    li $t2, 0                # Indice = 0

cicloRicercaLibro:
    # Se abbiamo controllato tutti i libri, non c'e'
    beq $t2, $t0, libroNonTrovato

    # Confronta l'ID del record (offset 0) con quello cercato
    lw $t4, 0($t1)
    beq $t4, $t3, libroTrovato

    # Passa al prossimo record 
    addi $t1, $t1, 32
    addi $t2, $t2, 1

    j cicloRicercaLibro
   
# Funzione libro trovato
libroTrovato:
    # Controlla se il libro e' attivo (offset 28)
    lw $t4, 28($t1)
    beqz $t4, libroEliminato

    li $v0, 4
    la $a0, titoloLibroTrovato
    syscall

    # Stampa il record: $a0 = indirizzo del record
    move $a0, $t1
    jal stampaRecordLibro

    j fineRicercaLibro

# Gestione casi particolari ed eccezioni
idLibroNonValido:
    li $v0, 4
    la $a0, messaggioIDLibroNo
    syscall

    j richiediIDLibro

libroNonTrovato:
    li $v0, 4
    la $a0, messaggioLibroNonTrovato
    syscall

    li $v0, 1
    move $a0, $t3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineRicercaLibro

libroEliminato:
    li $v0, 4
    la $a0, messaggioLibroEliminato
    syscall

    j fineRicercaLibro

ricercaDatabaseVuoto:
    li $v0, 4
    la $a0, msgNessunLibro
    syscall

# Ripristino $ra e ritorno
fineRicercaLibro:
    lw $ra, 0($sp)
    addi $sp, $sp, 4

    jr $ra


# Procedura che stampa un solo libro
# Input: $a0 = indirizzo del record da stampare

# Riutilizzabile nei punti 6 e 7 dato che e separata
# Usa $t5 non chiama altre procedure, non salviamo nulla sullo stack

stampaRecordLibro:
    # Copia l'indirizzo del record: $a0 serve alle syscall
    move $t5, $a0
    
    # Stampa ID
    li $v0, 4
    la $a0, msglblID
    syscall

    lw $a0, 0($t5)
    li $v0, 1
    syscall

    # Stampa titolo
    li $v0, 4
    la $a0, msglblTitolo
    syscall

    lw $a0, 4($t5)
    li $v0, 4
    syscall

    # Stampa autore
    li $v0, 4
    la $a0, msglblAutore
    syscall

    lw $a0, 8($t5)
    li $v0, 4
    syscall

    # Stampa anno
    li $v0, 4
    la $a0, msglblAnno
    syscall

    lw $a0, 12($t5)
    li $v0, 1
    syscall

    # Stampa categoria
    li $v0, 4
    la $a0, msglblCategoria
    syscall

    lw $a0, 16($t5)
    li $v0, 4
    syscall

    # Stampa copie totali
    li $v0, 4
    la $a0, msglblTotali
    syscall

    lw $a0, 20($t5)
    li $v0, 1
    syscall

    # Stampa copie disponibili
    li $v0, 4
    la $a0, msglblDisponibili
    syscall

    lw $a0, 24($t5)
    li $v0, 1
    syscall

    # Vai a capo
    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra
