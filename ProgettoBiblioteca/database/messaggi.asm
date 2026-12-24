.data
# CONVENZIONE:
# msg sempre davanti ai messaggi
# msg + lbl davanti ai messaggi di stampa

# --- Menu ---
msgMenu1: .asciiz "\n===== GESTIONE BIBLIOTECA =====\n"
msgMenu2: .asciiz " 0) Popola il database\n"
msgMenu3: .asciiz " 1) Inserisci un nuovo libro\n"
msgMenu4: .asciiz " 2) Inserisci un nuovo utente\n"
msgMenu5: .asciiz " 3) Stampa tutti i libri\n"
msgMenu6: .asciiz " 4) Stampa tutti gli utenti\n"
msgMenu7: .asciiz " 5) Cerca un libro per ID\n"
msgMenu8: .asciiz " 6) Cerca un libro per titolo\n"
msgMenu9: .asciiz " 7) Cerca un libro per autore\n"
msgMenu10: .asciiz " 8) Cerca un utente per ID \n"
msgMenu11: .asciiz " 9) Presta un libro ad un utente\n"
msgMenu12: .asciiz "10) Restituisci un libro\n"
msgMenu13: .asciiz "11) Stampa tutti i prestiti attivi\n"
msgMenu14: .asciiz "12) Stampa tutti i prestiti scaduti\n"
msgMenu15: .asciiz "13) Stampa tutti i libri in prestito ad un utente\n"
msgMenu16: .asciiz "14) Stampa i libri più prestati\n"
msgMenu17: .asciiz "15) Stampa gli utenti per numero di prestiti\n"
msgMenu18: .asciiz "16) Stampa le statistiche per i generi\n"
msgMenu19: .asciiz "17) Cancella un libro logicamente\n"
msgMenu20: .asciiz "18) Cancella un utente logicamente\n"
msgMenu21: .asciiz "19) RICORSIVO: Stampa tutti i libri in prestito ad un utente\n"
msgMenu22: .asciiz "Scelta: "

#1 - inserimento Libri
msgInserimentoLibro: .asciiz "\n===== INSERIMENTO NUOVO LIBRO =====\n"
msgTitolo:    .asciiz "\nInserisci titolo: "
msgAutore:    .asciiz "Inserisci autore: "
msgAnno:      .asciiz "Inserisci anno di pubblicazione: "
msgCategoria: .asciiz "Inserisci categoria: "
msgCopie:     .asciiz "Inserisci numero di copie: "
msgInserito:  .asciiz "\nLibro inserito correttamente con ID: "

#2 - Inserimento utenti
msgNome: .asciiz "\nInserisci nome: "
msgCognome: .asciiz "Inserisci cognome: "
msgEta: .asciiz "Inserisci eta': "
msgUtenteInserito: .asciiz "\nUtente inserito correttamente con ID: "

#3 - Stampa Libri
msgTitoloLibri:        .asciiz "\n========== LIBRI ==========\n"
msglblID:            .asciiz " | ID: "
msglblTitolo:        .asciiz " | Titolo: "
msglblAutore:        .asciiz " | Autore: "
msglblAnno:          .asciiz " | Anno: "
msglblCategoria:     .asciiz " | Categoria: "
msglblTotali:        .asciiz " | Copie totali: "
msglblDisponibili:   .asciiz " | Copie disponibili: "
msglblAttivo:        .asciiz " | Attivo: "

#4 - Stampa utenti
msglblTitoloUtenti:       .asciiz "\n========== UTENTI ==========\n"
msglblNome:          .asciiz " | Nome: "
msglblCognome:       .asciiz " | Cognome: "
msglblEta:           .asciiz " | Eta: "
msglblPrestitiAttuali: .asciiz " | Prestiti attuali: "

#altro (non ancora cernito)
titoloPrestiti:     .asciiz "\n========== PRESTITI ==========\n"
labelIDUtente:      .asciiz " | ID utente: "
labelIDLibro:       .asciiz " | ID libro: "
labelGiornoPrestito: .asciiz " | Giorno prestito: "
labelGiornoRestituzione: .asciiz " | Giorno restituzione: "
labelRestituito:    .asciiz " | Restituito: "
messaggioPopolamentoRiuscito: .asciiz "\nDatabase popolato correttamente!\n"
messaggioNessunUtente: .asciiz "\nNessun utente presente nel database.\n"
msgPrestitoTitolo: .asciiz "===== PRESTITO LIBRO ======"
msgPrestitoUtente: .asciiz "INSERISCI I DATI DELL'UTENTE"
nuovaRiga:          .asciiz "\n"

# --- ERRORI ---
#POPOLAMENTO
msgDatabaseGiaPopolato: .asciiz "\nImpossibile popolare il database: i dati sono gia' presenti.\n"
# MENU
msgSceltaNo: .asciiz "\nScelta non valida.\n"
msgUscita:   .asciiz "\nProgramma terminato.\n"
#1 - inserimento Libri (ERRORI)
msgAnnoNo:    .asciiz "Anno non valido (ammesso da 1 a 2100).\n"
msgCopieNo:   .asciiz "Numero di copie non valido (minimo 1).\n"
msgPieno:     .asciiz "\nDatabase libri pieno: impossibile inserire altri libri.\n"
#2 - Inserimento utenti (ERRORI)
msgEtaNo: .asciiz "Eta' non valida (ammessa da 1 a 120).\n"
msgUtentiPieno: .asciiz "\nDatabase utenti pieno: impossibile inserire altri utenti.\n"
#3 - Stampa libri (ERRORI)
msgNessunLibro: .asciiz "Nessun libro presente nel database.\n"

.text
stampaMenu:

    li $v0, 4 #carica in v0 il valore 4 (che identifica un operazione di sistema: la stampa)
    la $a0, msgMenu1 #carica in a0 l'indirizzo in memoria di messaggioMenu (non il contenuto)
    syscall #dice al simulatore di eseguire l'operazione richiesta (v0 l'operazione, a0 dove si trova la stringa da stampare)

    li $v0, 4
    la $a0, msgMenu2
    syscall

    li $v0, 4
    la $a0, msgMenu3
    syscall

    li $v0, 4
    la $a0, msgMenu4
    syscall

    li $v0, 4
    la $a0, msgMenu5
    syscall

    li $v0, 4
    la $a0, msgMenu6
    syscall

    li $v0, 4
    la $a0, msgMenu7
    syscall

    li $v0, 4
    la $a0, msgMenu8
    syscall

    li $v0, 4
    la $a0, msgMenu9
    syscall

    li $v0, 4
    la $a0, msgMenu10
    syscall

    li $v0, 4
    la $a0, msgMenu11
    syscall

    li $v0, 4
    la $a0, msgMenu12
    syscall

    li $v0, 4
    la $a0, msgMenu13
    syscall

    li $v0, 4
    la $a0, msgMenu14
    syscall

    li $v0, 4
    la $a0, msgMenu15
    syscall

    li $v0, 4
    la $a0, msgMenu16
    syscall

    li $v0, 4
    la $a0, msgMenu17
    syscall

    li $v0, 4
    la $a0, msgMenu18
    syscall

    li $v0, 4
    la $a0, msgMenu19
    syscall

    li $v0, 4
    la $a0, msgMenu20
    syscall

    li $v0, 4
    la $a0, msgMenu21
    syscall

    li $v0, 4
    la $a0, msgMenu22
    syscall

    jr $ra