# METODO 19

# Dati della stampa RICORSIVA dei libri in prestito a un utente (punto 19)

.data
titoloLibriUtenteRic: .asciiz "\n===== LIBRI IN PRESTITO ALL'UTENTE (RICORSIVO) =====\n"

.text
# Stampa ricorsiva di tutti i libri attualmente in prestito a un utente

# Fa la stessa cosa del punto 13 (libriUtente.asm), ma la scansione del
# database prestiti non usa un ciclo: e' fatta dalla procedura ricorsiva
# libriUtenteRic, che esamina un prestito e poi richiama se stessa sul resto.

# Procedure riutilizzate:
# trovaUtente, trovaLibro (ricercaRecord.asm)  -> da ID a indirizzo del record
# stampaRecordUtente      (ricercaUtente.asm)  -> stampa dell'utente
# stampaRecordLibro       (05_ricercaLibro.asm) -> stampa di un libro
# Messaggi riutilizzati da libriUtente.asm e ricercaUtente.asm

# Registri in uso:
# $s0 = ID dell'utente cercato
# $s1 = indirizzo del record utente, poi numero di libri trovati

stampaLibriUtenteRicorsivo:
    # Salvataggio dei registri in stack (3 parole = 12 byte)
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    # Controllo se il database utenti e vuoto
    lw $t0, numUtenti
    beqz $t0, ricDatabaseVuoto

# Lettura dell'ID dell'utente
ricRichiediIDUtente:
    li $v0, 4
    la $a0, messaggioRichiestaIDPrestiti     # definito in libriUtente.asm
    syscall

    li $v0, 5
    syscall

    # Gli ID partono da 1: un valore <= 0 non e' valido
    blez $v0, ricIDNonValido

    move $s0, $v0            # $s0 = ID utente

    # Ricerca dell'utente: $v0 = indirizzo del record oppure 0
    move $a0, $s0
    jal trovaUtente
    beqz $v0, ricUtenteNonTrovato

    # Utente eliminato logicamente (active flag, offset 16)
    lw $t0, 16($v0)
    beqz $t0, ricUtenteEliminato

    # Intestazione e dati dell'utente
    move $s1, $v0            # salva l'indirizzo: $v0 serve alla syscall

    li $v0, 4
    la $a0, titoloLibriUtenteRic
    syscall

    move $a0, $s1
    jal stampaRecordUtente

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    # Prima chiamata ricorsiva: parte dal primo prestito
    la $a0, prestiti         # $a0 = indirizzo del primo prestito
    lw $a1, numPrestiti      # $a1 = prestiti da esaminare
    move $a2, $s0            # $a2 = ID utente
    jal libriUtenteRic

    move $s1, $v0            # $s1 = numero di libri stampati
    beqz $s1, ricNessunLibro

    # Stampa il numero di libri in prestito
    li $v0, 4
    la $a0, messaggioTotaleLibriUtente      # definito in libriUtente.asm
    syscall

    li $v0, 1
    move $a0, $s1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineLibriUtenteRicorsivo


# Procedura ricorsiva: libriUtenteRic
# Input:  $a0 = indirizzo del prestito corrente
#         $a1 = numero di prestiti ancora da esaminare
#         $a2 = ID dell'utente
# Output: $v0 = numero di libri stampati da questo prestito in poi
#
# Caso base:  $a1 = 0 -> non ci sono altri prestiti, $v0 = 0
# Passo:      se il prestito corrente e' attivo e appartiene all'utente
#             stampa il libro (conta 1, altrimenti 0), poi richiama se stessa
#             su (prestito successivo, $a1 - 1) e somma il risultato.
#
# Stack frame di ogni chiamata (5 parole = 20 byte):
# 0 = $ra, 4 = $a0, 8 = $a1, 12 = $a2, 16 = libro contato (0 o 1)

libriUtenteRic:
    # Caso base: nessun prestito rimasto
    bnez $a1, ricPassoRicorsivo
    li $v0, 0
    jr $ra

ricPassoRicorsivo:
    addi $sp, $sp, -20
    sw $ra, 0($sp)
    sw $a0, 4($sp)
    sw $a1, 8($sp)
    sw $a2, 12($sp)
    sw $zero, 16($sp)        # per ora il prestito corrente non conta

    # Saltiamo i prestiti gia' restituiti (returned flag, offset 20)
    lw $t0, 20($a0)
    bnez $t0, ricChiamataSuccessiva

    # Saltiamo i prestiti di altri utenti (ID utente, offset 4)
    lw $t0, 4($a0)
    bne $t0, $a2, ricChiamataSuccessiva

    # Prestito attivo dell'utente: cerchiamo il libro (ID libro, offset 8)
    lw $a0, 8($a0)
    jal trovaLibro
    beqz $v0, ricChiamataSuccessiva         # libro inesistente: lo ignoriamo

    # Stampa del libro
    move $a0, $v0
    jal stampaRecordLibro

    li $t0, 1
    sw $t0, 16($sp)          # questo prestito conta 1

ricChiamataSuccessiva:
    # Ripristina i parametri (le jal possono averli modificati)
    lw $a0, 4($sp)
    lw $a1, 8($sp)
    lw $a2, 12($sp)

    # Chiamata ricorsiva sul resto del database
    addi $a0, $a0, 24        # prestito successivo (24 byte)
    addi $a1, $a1, -1        # un prestito in meno da esaminare
    jal libriUtenteRic

    # Risultato = libri trovati nel resto + questo prestito (0 o 1)
    lw $t0, 16($sp)
    add $v0, $v0, $t0

    lw $ra, 0($sp)
    addi $sp, $sp, 20
    jr $ra


# Gestione eccezioni e casi particolari
ricIDNonValido:
    li $v0, 4
    la $a0, messaggioIDUtenteNo          # definito in ricercaUtente.asm
    syscall

    j ricRichiediIDUtente

ricUtenteNonTrovato:
    li $v0, 4
    la $a0, messaggioUtenteNonTrovato    # "Nessun utente trovato con ID: "
    syscall

    li $v0, 1
    move $a0, $s0
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineLibriUtenteRicorsivo

ricUtenteEliminato:
    li $v0, 4
    la $a0, messaggioUtenteEliminato     # definito in ricercaUtente.asm
    syscall

    j fineLibriUtenteRicorsivo

ricNessunLibro:
    li $v0, 4
    la $a0, messaggioNessunLibroUtente   # definito in libriUtente.asm
    syscall

    j fineLibriUtenteRicorsivo

ricDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunUtente
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineLibriUtenteRicorsivo:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    addi $sp, $sp, 12

    jr $ra
