.data
.include "../database/database_libri.asm"
.include "../database/database_utenti.asm"
.include "../database/database_prestiti.asm"
.include "../database/messaggi.asm"
.include "../database/popolamento_libri.asm"
.include "../database/popolamento_utenti.asm"
.include "../database/popolamento_prestiti.asm"

.text
.globl main

.include "inserimentoLibri.asm"
.include "stampaLibri.asm"


# =====================================================
# MENU PRINCIPALE
# =====================================================

main:

    li $v0, 4 #carica in v0 il valore 4 (che identifica un operazione di sistema: la stampa)
    la $a0, messaggioMenu #carica in a0 l'indirizzo in memoria di messaggioMenu (non il contenuto)
    syscall #dice al simulatore di eseguire l'operazione richiesta (v0 l'operazione, a0 dove si trova la stringa da stampare)

    li $v0, 5 # Legge la scelta dell'utente
    syscall

    li $t0, 0
    beq $v0, $t0, eseguiPopolamento

    li $t0, 1
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 2
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 3
    beq $v0, $t0, eseguiStampaLibri

    li $t0, 4
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 5
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 6
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 7
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 8
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 9
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 10
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 11
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 12
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 13
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 14
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 15
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 16
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 17
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 18
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 19
    beq $v0, $t0, eseguiInserimentoLibro

    li $v0, 4
    la $a0, messaggioSceltaNo
    syscall
    j main

eseguiInserimentoLibro:
    jal inserisciLibro
    j main

eseguiStampaLibri:
    jal stampaTuttiLibri
    j main

eseguiPopolamento:

    # Controlla se il database e gia stato popolato
    lw $t0, numLibri
    bnez $t0, databaseGiaPopolato

    # Popolamento dei tre database
    jal popolaLibri
    jal popolaUtenti
    jal popolaPrestiti

    # Messaggio di conferma
    li $v0, 4
    la $a0, messaggioPopolamentoRiuscito
    syscall

    j main


databaseGiaPopolato:

    li $v0, 4
    la $a0, messaggioDatabaseGiaPopolato
    syscall

    j main

esci:
    li $v0, 4
    la $a0, messaggioUscita
    syscall

    li $v0, 10
    syscall