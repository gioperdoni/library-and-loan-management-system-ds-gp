.data

# =====================================================
# MESSAGGI
# =====================================================

messaggioMenu:      .asciiz "\n===== GESTIONE BIBLIOTECA =====\n1) Mostra il contenuto del database\n2) Inserisci un nuovo libro\n0) Esci\nScelta: "
messaggioSceltaNo:  .asciiz "\nScelta non valida.\n"
messaggioUscita:    .asciiz "\nProgramma terminato.\n"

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