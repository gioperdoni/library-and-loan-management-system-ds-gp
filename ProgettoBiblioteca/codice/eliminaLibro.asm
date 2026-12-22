
# Dati dell'eliminazione logica di un libro (punto 17)

.data
messaggioRichiestaIDElimina: .asciiz "\nInserisci l'ID del libro da eliminare: "
messaggioLibroGiaEliminato:  .asciiz "\nIl libro e' gia' stato eliminato.\n"
messaggioLibroInPrestito:    .asciiz "\nImpossibile eliminare il libro: prestiti non ancora restituiti: "
titoloLibroDaEliminare:      .asciiz "\n---------- LIBRO DA ELIMINARE ----------\n"
messaggioConfermaElimina:    .asciiz "Confermi l'eliminazione? (1 = si, 0 = no): "
messaggioLibroEliminatoOk:   .asciiz "\nLibro eliminato correttamente.\n"
messaggioEliminaAnnullata:   .asciiz "\nEliminazione annullata.\n"

.text
# Eliminazione logica di un libro

# Il record NON viene cancellato dalla memoria: si azzera solo l'active flag
# (offset 28). Tutte le altre funzioni (stampa, ricerche) saltano i libri con
# flag = 0, quindi il libro "sparisce" ma i suoi dati restano nel database.

# Controlli prima di eliminare:
# 1. l'ID deve essere > 0 ed esistere nel database
# 2. il libro non deve essere gia' eliminato
# 3. il libro non deve avere prestiti non ancora restituiti
# 4. l'utente deve confermare l'operazione

# Procedure riutilizzate:
# trovaLibro        (ricercaRecord.asm) -> da ID a indirizzo del record
# stampaRecordLibro (ricercaLibro.asm)  -> stampa del libro da eliminare

# Registri in uso:
# $s0 = indirizzo del record del libro
# $s1 = ID del libro
# $t0-$t4 = controllo dei prestiti (nessuna jal in mezzo)

eliminaLibro:
    # Salvataggio dei registri in stack (3 parole = 12 byte)
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    # Controllo se il database e vuoto
    lw $t0, numLibri
    beqz $t0, eliminaDatabaseVuoto

# Lettura dell'ID del libro
richiediIDElimina:
    li $v0, 4
    la $a0, messaggioRichiestaIDElimina
    syscall

    li $v0, 5
    syscall

    # Gli ID partono da 1: un valore <= 0 non e' valido
    blez $v0, idEliminaNonValido

    move $s1, $v0            # $s1 = ID del libro

    # 1. Il libro esiste? $v0 = indirizzo del record oppure 0
    move $a0, $s1
    jal trovaLibro
    beqz $v0, eliminaLibroNonTrovato

    move $s0, $v0            # $s0 = indirizzo del record

    # 2. Il libro e' gia' eliminato? (active flag, offset 28)
    lw $t0, 28($s0)
    beqz $t0, libroGiaEliminato

    # 3. Conteggio dei prestiti non restituiti di questo libro
    lw $t0, numPrestiti      # $t0 = numero di prestiti
    la $t1, prestiti         # $t1 = indirizzo del prestito corrente
    li $t2, 0                # $t2 = indice
    li $t3, 0                # $t3 = prestiti attivi del libro

cicloControlloPrestiti:
    beq $t2, $t0, fineControlloPrestiti

    lw $t4, 20($t1)                      # returned flag (offset 20)
    bnez $t4, prossimoControlloPrestito  # gia' restituito: non conta

    lw $t4, 8($t1)                       # ID libro del prestito (offset 8)
    bne $t4, $s1, prossimoControlloPrestito

    addi $t3, $t3, 1                     # prestito attivo di questo libro

prossimoControlloPrestito:
    addi $t1, $t1, 24                    # prestito successivo (24 byte)
    addi $t2, $t2, 1
    j cicloControlloPrestiti

fineControlloPrestiti:
    bnez $t3, libroAncoraInPrestito

    # 4. Mostra il libro e chiede conferma
    li $v0, 4
    la $a0, titoloLibroDaEliminare
    syscall

    move $a0, $s0
    jal stampaRecordLibro

    li $v0, 4
    la $a0, messaggioConfermaElimina
    syscall

    li $v0, 5
    syscall

    # Qualsiasi risposta diversa da 1 annulla l'operazione
    li $t0, 1
    bne $v0, $t0, eliminazioneAnnullata

    # Eliminazione logica: active flag = 0
    sw $zero, 28($s0)

    li $v0, 4
    la $a0, messaggioLibroEliminatoOk
    syscall

    j fineEliminaLibro

# Gestione eccezioni e casi particolari
idEliminaNonValido:
    li $v0, 4
    la $a0, messaggioIDLibroNo           # definito in ricercaLibro.asm
    syscall

    j richiediIDElimina

eliminaLibroNonTrovato:
    li $v0, 4
    la $a0, messaggioLibroNonTrovato     # "Nessun libro trovato con ID: "
    syscall

    li $v0, 1
    move $a0, $s1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineEliminaLibro

libroGiaEliminato:
    li $v0, 4
    la $a0, messaggioLibroGiaEliminato
    syscall

    j fineEliminaLibro

libroAncoraInPrestito:
    li $v0, 4
    la $a0, messaggioLibroInPrestito
    syscall

    li $v0, 1
    move $a0, $t3            # numero di prestiti attivi
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineEliminaLibro

eliminazioneAnnullata:
    li $v0, 4
    la $a0, messaggioEliminaAnnullata
    syscall

    j fineEliminaLibro

eliminaDatabaseVuoto:
    li $v0, 4
    la $a0, nuovaRiga
    syscall

    li $v0, 4
    la $a0, messaggioNessunLibro
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineEliminaLibro:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    addi $sp, $sp, 12

    jr $ra
