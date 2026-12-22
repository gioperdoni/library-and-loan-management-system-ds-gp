
# Dati della stampa dei libri in prestito a un utente (punto 13)

.data
messaggioRichiestaIDPrestiti: .asciiz "\nInserisci l'ID dell'utente: "
titoloLibriUtente:            .asciiz "\n========== LIBRI IN PRESTITO ALL'UTENTE ==========\n"
messaggioNessunLibroUtente:   .asciiz "L'utente non ha libri in prestito.\n"
messaggioTotaleLibriUtente:   .asciiz "\nLibri in prestito: "

.text
# Stampa di tutti i libri attualmente in prestito a un utente

# Chiede l'ID di un utente, controlla che esista e sia attivo, ne stampa i dati
# e poi scorre il database prestiti: per ogni prestito NON restituito
# (returned flag = 0) di quell'utente cerca il libro e lo stampa.

# Procedure riutilizzate:
# trovaUtente, trovaLibro (ricercaRecord.asm)  -> da ID a indirizzo del record
# stampaRecordUtente      (ricercaUtente.asm)  -> stampa dell'utente
# stampaRecordLibro       (ricercaLibro.asm)   -> stampa di un libro

# Registri in uso:
# $s0 = ID dell'utente cercato
# $s1 = indirizzo del prestito corrente
# $s2 = indice del ciclo
# $s3 = numero di libri in prestito trovati
# $s4 = numero di prestiti presenti (numPrestiti)
# Registri $s perche' devono sopravvivere alle jal

stampaLibriUtente:
    # Salvataggio dei registri in stack (6 parole = 24 byte)
    addi $sp, $sp, -24
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)

    # Controllo se il database utenti e vuoto
    lw $t0, numUtenti
    beqz $t0, libriUtenteDatabaseVuoto

# Lettura dell'ID dell'utente
richiediIDLibriUtente:
    li $v0, 4
    la $a0, messaggioRichiestaIDPrestiti
    syscall

    li $v0, 5
    syscall

    # Gli ID partono da 1: un valore <= 0 non e' valido
    blez $v0, idLibriUtenteNonValido

    move $s0, $v0            # $s0 = ID utente

    # Ricerca dell'utente: $v0 = indirizzo del record oppure 0
    move $a0, $s0
    jal trovaUtente
    beqz $v0, libriUtenteNonTrovato

    # Utente eliminato logicamente (active flag, offset 16)
    lw $t0, 16($v0)
    beqz $t0, libriUtenteEliminato

    # Intestazione e dati dell'utente
    move $s1, $v0            # salva l'indirizzo: $v0 serve alla syscall

    li $v0, 4
    la $a0, titoloLibriUtente
    syscall

    move $a0, $s1
    jal stampaRecordUtente

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    # Scansione di tutti i prestiti
    lw $s4, numPrestiti
    la $s1, prestiti         # Primo prestito
    li $s2, 0                # Indice = 0
    li $s3, 0                # Libri trovati = 0

cicloLibriUtente:
    beq $s2, $s4, fineScansioneLibriUtente

    # Saltiamo i prestiti gia' restituiti (returned flag, offset 20)
    lw $t0, 20($s1)
    bnez $t0, prossimoPrestitoUtente

    # Saltiamo i prestiti di altri utenti (ID utente, offset 4)
    lw $t0, 4($s1)
    bne $t0, $s0, prossimoPrestitoUtente

    # Prestito attivo dell'utente: cerchiamo il libro (ID libro, offset 8)
    lw $a0, 8($s1)
    jal trovaLibro
    beqz $v0, prossimoPrestitoUtente     # libro inesistente: lo ignoriamo

    # Stampa del libro
    move $a0, $v0
    jal stampaRecordLibro

    addi $s3, $s3, 1

prossimoPrestitoUtente:
    # Passa al prestito successivo (24 byte)
    addi $s1, $s1, 24
    addi $s2, $s2, 1

    j cicloLibriUtente

fineScansioneLibriUtente:
    beqz $s3, nessunLibroUtente

    # Stampa il numero di libri in prestito
    li $v0, 4
    la $a0, messaggioTotaleLibriUtente
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineLibriUtente

# Gestione eccezioni e casi particolari
idLibriUtenteNonValido:
    li $v0, 4
    la $a0, messaggioIDUtenteNo          # definito in ricercaUtente.asm
    syscall

    j richiediIDLibriUtente

libriUtenteNonTrovato:
    li $v0, 4
    la $a0, messaggioUtenteNonTrovato    # "Nessun utente trovato con ID: "
    syscall

    li $v0, 1
    move $a0, $s0
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineLibriUtente

libriUtenteEliminato:
    li $v0, 4
    la $a0, messaggioUtenteEliminato     # definito in ricercaUtente.asm
    syscall

    j fineLibriUtente

nessunLibroUtente:
    li $v0, 4
    la $a0, messaggioNessunLibroUtente
    syscall

    j fineLibriUtente

libriUtenteDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunUtente
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineLibriUtente:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    lw $s4, 20($sp)
    addi $sp, $sp, 24

    jr $ra
