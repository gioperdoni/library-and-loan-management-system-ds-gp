
# Dati della ricerca libri in base all'autore (punto 7)

.data
messaggioRichiestaAutore: .asciiz "\nInserisci l'autore (o una parte del nome) da cercare: "
messaggioNessunAutore:    .asciiz "\nNessun libro trovato per questo autore.\n"

.text
# Ricerca libri per autore

# Chiede all'utente un testo, scorre tutti i libri attivi e stampa quelli il cui autore
# contiene il testo inserito (senza distinguere maiuscole e minuscole).
# Funziona come la ricerca per titolo, ma confronta il campo autore (offset 8).

# Procedure riutilizzate:
# contieneTesto     (ricercaTitolo.asm) -> confronto tra stringhe
# stampaRecordLibro (ricercaLibro.asm)  -> stampa di un libro
# bufferRicerca     (ricercaTitolo.asm) -> spazio per il testo inserito

# Registri in uso:
# $s0 = numero di libri presenti (numLibri)
# $s1 = indirizzo del record corrente
# $s2 = indice del ciclo
# $s3 = numero di libri trovati
# Usiamo registri $s perche' devono sopravvivere alle chiamate jal

cercaLibriPerAutore:
    # Salvataggio dei registri in stack
    addi $sp, $sp, -20
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)

    # Controllo se il database e vuoto
    lw $s0, numLibri
    beqz $s0, ricercaAutoreDatabaseVuoto

# Lettura del testo da cercare
richiediAutoreRicerca:
    li $v0, 4
    la $a0, messaggioRichiestaAutore
    syscall

    li $v0, 8
    la $a0, bufferRicerca
    li $a1, 64
    syscall

    # Rimozione carattere che manda a capo ('\n' = 10), sostituito con 0 (fine stringa)
    la $t0, bufferRicerca

cicloRimuoviACapoAutore:
    lb $t1, 0($t0)
    beqz $t1, controlloAutoreVuoto     # Fine stringa: nessun invio
    li $t2, 10
    beq $t1, $t2, sostituisciACapoAutore
    addi $t0, $t0, 1
    j cicloRimuoviACapoAutore

sostituisciACapoAutore:
    sb $zero, 0($t0)

controlloAutoreVuoto:
    # Se il primo carattere e' 0 l'utente ha premuto solo invio
    la $t0, bufferRicerca
    lb $t1, 0($t0)
    beqz $t1, testoAutoreVuoto

    # Scansione di tutti i libri
    la $s1, libri            # Primo record
    li $s2, 0                # Indice = 0
    li $s3, 0                # Libri trovati = 0

cicloRicercaAutore:
    beq $s2, $s0, fineScansioneAutore

    # Saltiamo i libri eliminati (active flag, offset 28)
    lw $t0, 28($s1)
    beqz $t0, prossimoLibroAutore

    # L'autore del libro contiene il testo cercato?
    lw $a0, 8($s1)           # $a0 = indirizzo dell'autore (offset 8)
    la $a1, bufferRicerca    # $a1 = testo cercato
    jal contieneTesto        # $v0 = 1 se contenuto, 0 altrimenti

    beqz $v0, prossimoLibroAutore

    # Al primo risultato stampa l'intestazione
    bnez $s3, stampaRisultatoAutore

    li $v0, 4
    la $a0, titoloRisultatiTitolo    # "---------- RISULTATI RICERCA ----------"
    syscall

stampaRisultatoAutore:
    move $a0, $s1
    jal stampaRecordLibro

    addi $s3, $s3, 1

prossimoLibroAutore:
    # Passa al record successivo (32 byte)
    addi $s1, $s1, 32
    addi $s2, $s2, 1

    j cicloRicercaAutore

fineScansioneAutore:
    beqz $s3, nessunLibroConAutore

    # Stampa quanti libri sono stati trovati
    li $v0, 4
    la $a0, messaggioLibriTrovati
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineRicercaAutore

# Gestione eccezioni e casi particolari
testoAutoreVuoto:
    li $v0, 4
    la $a0, messaggioTitoloVuoto     # "Testo non valido: inserisci almeno un carattere"
    syscall

    j richiediAutoreRicerca

nessunLibroConAutore:
    li $v0, 4
    la $a0, messaggioNessunAutore
    syscall

    j fineRicercaAutore

ricercaAutoreDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunLibro
    syscall

# Fine procedura: ripristino dei registri e ritorno
fineRicercaAutore:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    addi $sp, $sp, 20

    jr $ra
