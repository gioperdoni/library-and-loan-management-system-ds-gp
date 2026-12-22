.text
    j main
    
.data
.include "../database/database_libri.asm"
.include "../database/database_utenti.asm"
.include "../database/database_prestiti.asm"
.include "../database/messaggi.asm"
.include "../database/popolamento_libri.asm"
.include "../database/popolamento_utenti.asm"
.include "../database/popolamento_prestiti.asm"

.globl main

.include "../codice/inserimentoLibri.asm"
.include "../codice/inserimentoUtenti.asm"
.include "../codice/stampaUtenti.asm"
.include "../codice/stampaLibri.asm"
.include "../codice/ricercaLibro.asm"
.include "../codice/ricercaTitolo.asm"
.include "../codice/ricercaAutore.asm"
.include "../codice/ricercaUtente.asm"
.include "../codice/stampaPrestiti.asm"
.include "../codice/prestitiScaduti.asm"
.include "../codice/ricercaRecord.asm"
.include "../codice/libriUtente.asm"
.include "../codice/eliminaLibro.asm"


# Menu principale
main:

    jal stampaMenu

    li $v0, 5 # Lettura della scelta dell'utente
    syscall

    li $t0, 0
    beq $v0, $t0, eseguiPopolamento

    li $t0, 1
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 2
    beq $v0, $t0, eseguiInserimentoUtente

    li $t0, 3
    beq $v0, $t0, eseguiStampaLibri

    li $t0, 4
    beq $v0, $t0, eseguiStampaUtenti

    li $t0, 5
    beq $v0, $t0, eseguiRicercaLibro

    li $t0, 6
    beq $v0, $t0, eseguiRicercaTitolo

    li $t0, 7
    beq $v0, $t0, eseguiRicercaAutore

    li $t0, 8
    beq $v0, $t0, eseguiRicercaUtente

    li $t0, 9
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 10
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 11
    beq $v0, $t0, eseguiStampaPrestitiAttivi

    li $t0, 12
    beq $v0, $t0, eseguiStampaPrestitiScaduti

    li $t0, 13
    beq $v0, $t0, eseguiStampaLibriUtente

    li $t0, 14
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 15
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 16
    beq $v0, $t0, eseguiInserimentoLibro

    li $t0, 17
    beq $v0, $t0, eseguiEliminaLibro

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

eseguiInserimentoUtente:
    jal inserisciUtente
    j main

eseguiStampaLibri:
    jal stampaTuttiLibri
    j main

eseguiStampaUtenti:
    jal stampaTuttiUtenti
    j main

eseguiRicercaLibro:
    jal cercaLibroPerID
    j main

eseguiRicercaTitolo:
    jal cercaLibriPerTitolo
    j main

eseguiRicercaAutore:
    jal cercaLibriPerAutore
    j main

eseguiRicercaUtente:
    jal cercaUtentePerID
    j main

eseguiStampaPrestitiAttivi:
    jal stampaPrestitiAttivi
    j main

eseguiStampaPrestitiScaduti:
    jal stampaPrestitiScaduti
    j main

eseguiStampaLibriUtente:
    jal stampaLibriUtente
    j main

eseguiEliminaLibro:
    jal eliminaLibro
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

# Gestore delle eccezioni (input non numerico nella syscall 5)
.include "../codice/gestioneEccezioni.asm"