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

#.include "../codice/MandatoryFeature1.asm"
.include "../codice/01_inserimentoLibri.asm"
.include "../codice/02_inserimentoUtenti.asm"
.include "../codice/03_stampaLibri.asm"
.include "../codice/04_stampaUtenti.asm"
.include "../codice/05_ricercaLibro.asm"
.include "../codice/06_ricercaTitolo.asm"
.include "../codice/09_prestitoLibro.asm"
.include "../codice/10_restituisciLibri.asm"
.include "../codice/14_libriPiuPrestati.asm"
.include "../codice/15_utentiPiuPrestiti.asm"
.include "../codice/16_statisticheGeneri.asm"
.include "../codice/18_cancellaUtente.asm"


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
    beq $v0, $t0, esegui

    li $t0, 8
    beq $v0, $t0, esegui

    li $t0, 9
    beq $v0, $t0, eseguiPrestitoLibro

    li $t0, 10
    beq $v0, $t0, eseguiRestituzioneLibro

    li $t0, 11
    beq $v0, $t0, esegui

    li $t0, 12
    beq $v0, $t0, esegui

    li $t0, 13
    beq $v0, $t0, esegui

    li $t0, 14
    beq $v0, $t0, eseguiLibriPiuPrestati

    li $t0, 15
    beq $v0, $t0, eseguiUtentiPiuPrestiti

    li $t0, 16
    beq $v0, $t0, eseguiStatisticheGeneri

    li $t0, 17
    beq $v0, $t0, esegui

    li $t0, 18
    beq $v0, $t0, eseguiCancellaUtente

    li $t0, 19
    beq $v0, $t0, esegui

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

eseguiPrestitoLibro:
    jal PrestitoLibro
    j main

eseguiRestituzioneLibro:
    jal restituisciLibro
    j main

eseguiLibriPiuPrestati:
    jal stampaLibriPiuPrestati
    j main

eseguiUtentiPiuPrestiti:
    jal stampaUtentiPiuPrestiti
    j main

eseguiStatisticheGeneri:
    jal stampaStatisticheGeneri
    j main

eseguiCancellaUtente:
    jal cancellaUtente
    j main

esegui:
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
