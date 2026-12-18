.data

# =====================================================
# MESSAGGI
# =====================================================

#MENU
.data

messaggioMenu1: .asciiz "\n===== GESTIONE BIBLIOTECA =====\n"
messaggioMenu2: .asciiz "0) Popola il database\n"
messaggioMenu3: .asciiz "1) Inserisci un nuovo libro\n"
messaggioMenu4: .asciiz "2) Inserisci un nuovo utente\n"
messaggioMenu5: .asciiz "3) Stampa tutti i libri\n"
messaggioMenu6: .asciiz "4) Stampa tutti gli utenti\n"
messaggioMenu7: .asciiz "5) Cerca un libro\n"
messaggioMenu8: .asciiz "6) Cerca libri per titolo\n"
messaggioMenu9: .asciiz "Scelta: "

messaggioSceltaNo: .asciiz "\nScelta non valida.\n"
messaggioUscita:   .asciiz "\nProgramma terminato.\n"

#MF 1 - inserimento Libri
messaggioInserimentoLibro: .asciiz "\n===== INSERIMENTO NUOVO LIBRO =====\n"
messaggioTitolo:    .asciiz "\nInserisci titolo: "
messaggioAutore:    .asciiz "Inserisci autore: "
messaggioAnno:      .asciiz "Inserisci anno di pubblicazione: "
messaggioCategoria: .asciiz "Inserisci categoria: "
messaggioCopie:     .asciiz "Inserisci numero di copie: "
messaggioAnnoNo:    .asciiz "Anno non valido (ammesso da 1 a 2100).\n"
messaggioCopieNo:   .asciiz "Numero di copie non valido (minimo 1).\n"
messaggioPieno:     .asciiz "\nDatabase libri pieno: impossibile inserire altri libri.\n"
messaggioInserito:  .asciiz "\nLibro inserito correttamente con ID: "

titoloLibri:        .asciiz "\n========== LIBRI ==========\n"
titoloUtenti:       .asciiz "\n========== UTENTI ==========\n"
titoloPrestiti:     .asciiz "\n========== PRESTITI ==========\n"

labelID:            .asciiz "ID: "
labelTitolo:        .asciiz " | Titolo: "
labelAutore:        .asciiz " | Autore: "
labelAnno:          .asciiz " | Anno: "
labelCategoria:     .asciiz " | Categoria: "
labelTotali:        .asciiz " | Copie totali: "
labelDisponibili:   .asciiz " | Copie disponibili: "
labelAttivo:        .asciiz " | Attivo: "

labelNome:          .asciiz " | Nome: "
labelCognome:       .asciiz " | Cognome: "
labelEta:           .asciiz " | Eta: "
labelPrestitiAttuali: .asciiz " | Prestiti attuali: "

labelIDUtente:      .asciiz " | ID utente: "
labelIDLibro:       .asciiz " | ID libro: "
labelGiornoPrestito: .asciiz " | Giorno prestito: "
labelGiornoRestituzione: .asciiz " | Giorno restituzione: "
labelRestituito:    .asciiz " | Restituito: "

messaggioNome: .asciiz "\nInserisci nome: "
messaggioCognome: .asciiz "Inserisci cognome: "
messaggioEta: .asciiz "Inserisci eta': "
messaggioEtaNo: .asciiz "Eta' non valida (ammessa da 1 a 120).\n"
messaggioUtenteInserito: .asciiz "\nUtente inserito correttamente con ID: "
messaggioUtentiPieno: .asciiz "\nDatabase utenti pieno: impossibile inserire altri utenti.\n"

messaggioNessunLibro: .asciiz "Nessun libro presente nel database.\n"
messaggioDatabaseGiaPopolato: .asciiz "\nImpossibile popolare il database: i dati sono gia' presenti.\n"
messaggioPopolamentoRiuscito: .asciiz "\nDatabase popolato correttamente!\n"

messaggioNessunUtente: .asciiz "\nNessun utente presente nel database.\n"

nuovaRiga:          .asciiz "\n"

.text
stampaMenu:

    li $v0, 4 #carica in v0 il valore 4 (che identifica un operazione di sistema: la stampa)
    la $a0, messaggioMenu1 #carica in a0 l'indirizzo in memoria di messaggioMenu (non il contenuto)
    syscall #dice al simulatore di eseguire l'operazione richiesta (v0 l'operazione, a0 dove si trova la stringa da stampare)

    li $v0, 4
    la $a0, messaggioMenu2
    syscall

    li $v0, 4
    la $a0, messaggioMenu3
    syscall

    li $v0, 4
    la $a0, messaggioMenu4
    syscall

    li $v0, 4
    la $a0, messaggioMenu5
    syscall

    li $v0, 4
    la $a0, messaggioMenu6
    syscall

    li $v0, 4
    la $a0, messaggioMenu7
    syscall

    li $v0, 4
    la $a0, messaggioMenu8
    syscall

    li $v0, 4
    la $a0, messaggioMenu9
    syscall

    jr $ra