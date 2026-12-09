.data

# =====================================================
# MESSAGGI
# =====================================================

messaggioMenu: .asciiz "\n===== GESTIONE BIBLIOTECA =====\n\
1) Inserisci un nuovo libro\n\
2) Inserisci un nuovo utente\n\
3) Stampa tutti i libri\n\
4) Stampa tutti gli utenti\n\
5) Cerca un libro tramite ID\n\
6) Cerca un libro tramite titolo\n\
Scelta: "

messaggioSceltaNo: .asciiz "\nScelta non valida.\n"
messaggioUscita:   .asciiz "\nProgramma terminato.\n"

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

nuovaRiga:          .asciiz "\n"