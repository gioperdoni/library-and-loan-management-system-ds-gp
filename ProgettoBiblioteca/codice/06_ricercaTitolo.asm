
# Dati di ricerca in base al titolo

.data
messaggioRichiestaTitolo: .asciiz "\nInserisci il titolo (o una parte) da cercare: "
messaggioTitoloVuoto:     .asciiz "Testo non valido: inserisci almeno un carattere\n"
messaggioNessunTitolo:    .asciiz "\nNessun libro trovato con questo titolo.\n"
messaggioLibriTrovati:    .asciiz "\nLibri trovati: "
titoloRisultatiTitolo:    .asciiz "\n---------- RISULTATI RICERCA ----------\n"

# Spazio dove viene salvato il testo scritto dall'utente
.align 2
bufferRicerca: .space 64

.text
cercaLibriPerTitolo:    
    # Salvataggio dei registri in stack
    addi $sp, $sp, -20
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    
    # Controllo se il database e vuoto
    lw $s0, numLibri
    beqz $s0, ricercaTitoloDatabaseVuoto

# Lettura del testo da cercare
richiediTitoloRicerca:
    li $v0, 4
    la $a0, messaggioRichiestaTitolo
    syscall

    li $v0, 8
    la $a0, bufferRicerca
    li $a1, 64
    syscall

    # Rimozione carattere che manda a capo

    # La syscall 8 salva anche l'invio ('\n', si identifica con 10)
    # alla fine del testo: lo sostituiamo con 0 (fine stringa), dato che la ricerca cercherebbe anche l'invio
    la $t0, bufferRicerca

cicloRimuoviACapo:
    lb $t1, 0($t0)
    beqz $t1, controlloTestoVuoto      # Fine stringa: nessun invio
    li $t2, 10
    beq $t1, $t2, sostituisciACapo
    addi $t0, $t0, 1
    j cicloRimuoviACapo

sostituisciACapo:
    sb $zero, 0($t0)

controlloTestoVuoto:
    # Se il primo carattere e' 0 l'utente ha premuto solo invio
    la $t0, bufferRicerca
    lb $t1, 0($t0)
    beqz $t1, testoRicercaVuoto

    # Scansione di tutti i libri
    la $s1, libri            # Primo record
    li $s2, 0                # Indice = 0
    li $s3, 0                # Libri trovati = 0

cicloRicercaTitolo:
    beq $s2, $s0, fineScansioneTitolo

    # Saltiamo i libri eliminati (active flag, offset 28)
    lw $t0, 28($s1)
    beqz $t0, prossimoLibroTitolo

    # Il titolo del libro contiene il testo cercato?
    lw $a0, 4($s1)           # $a0 = indirizzo del titolo
    la $a1, bufferRicerca    # $a1 = testo cercato
    jal contieneTesto        # $v0 = 1 se contenuto, 0 altrimenti

    beqz $v0, prossimoLibroTitolo

    # Al primo risultato stampa l'intestazione
    bnez $s3, stampaRisultatoTitolo

    li $v0, 4
    la $a0, titoloRisultatiTitolo
    syscall

stampaRisultatoTitolo:
    move $a0, $s1
    jal stampaRecordLibro    # Procedura definita in ricercaLibro.asm

    addi $s3, $s3, 1

prossimoLibroTitolo:
    # Passa al record successivo (32 byte)
    addi $s1, $s1, 32
    addi $s2, $s2, 1

    j cicloRicercaTitolo

fineScansioneTitolo:
    beqz $s3, nessunLibroConTitolo

    li $v0, 4
    la $a0, messaggioLibriTrovati
    syscall

    li $v0, 1
    move $a0, $s3
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineRicercaTitolo

# Gestione eccezioni e casi particolari
testoRicercaVuoto:
    li $v0, 4
    la $a0, messaggioTitoloVuoto
    syscall

    j richiediTitoloRicerca

nessunLibroConTitolo:
    li $v0, 4
    la $a0, messaggioNessunTitolo
    syscall

    j fineRicercaTitolo

ricercaTitoloDatabaseVuoto:
    li $v0, 4
    la $a0, messaggioNessunLibro
    syscall

# Fine procedura e ritorno
fineRicercaTitolo:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    addi $sp, $sp, 20

    jr $ra

# Idea: si prova a "sovrapporre" il testo cercato al titolo partendo da ogni posizione possibile.
# Controlliamo se la stringa $a0 contiene la stringa $a1, senza distinguere maiuscole e minuscole.
# Input:  $a0 = indirizzo del testo in cui cercare (titolo)
#         $a1 = indirizzo del testo da cercare
# Output: $v0 = 1 se trovato, 0 se non trovato

# Registri usati:
# $t0 = posizione di partenza nel titolo
# $t1 = carattere corrente del titolo
# $t2 = carattere corrente del testo cercato
# $t3 = puntatore nel titolo durante il confronto
# $t4 = puntatore nel testo cercato durante il confronto
# $t6, $t7 = limiti 'A' e 'Z' per la conversione

# Non vengono chiamate altre procedure: non salviamo sullo stack

contieneTesto:
    move $t0, $a0
    li $t6, 65               # 'A'
    li $t7, 90               # 'Z'

cicloPartenza:
    # Ricomincia il confronto dalla posizione $t0
    move $t3, $t0
    move $t4, $a1

cicloConfronto:
    lb $t2, 0($t4)
    beqz $t2, testoTrovato   # Testo cercato finito: tutto coincide

    lb $t1, 0($t3)
    beqz $t1, testoNonTrovato    # Titolo finito: impossibile trovarlo

    # Converte in minuscolo il carattere del titolo
    blt $t1, $t6, titoloMinuscolo
    bgt $t1, $t7, titoloMinuscolo
    addi $t1, $t1, 32

titoloMinuscolo:
    # Converte in minuscolo il carattere che stiamo cercando
    blt $t2, $t6, cercatoMinuscolo
    bgt $t2, $t7, cercatoMinuscolo
    addi $t2, $t2, 32

cercatoMinuscolo:
    bne $t1, $t2, prossimaPartenza

    # Caratteri uguali: confronta i successivi
    addi $t3, $t3, 1
    addi $t4, $t4, 1
    j cicloConfronto

prossimaPartenza:
    # Caratteri diversi: riprova partendo una posizione successiva
    addi $t0, $t0, 1
    j cicloPartenza

testoTrovato:
    li $v0, 1
    jr $ra

testoNonTrovato:
    li $v0, 0
    jr $ra
