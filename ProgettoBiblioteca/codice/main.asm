.include "../database/database_libri.asm"
.include "../database/database_utenti.asm"
.include "../database/database_prestiti.asm"
.include "../database/messaggi.asm"

.text
.globl main


# =====================================================
# MENU PRINCIPALE
# =====================================================

main:

    li $v0, 4
    la $a0, messaggioMenu
    syscall

    li $v0, 5               # Legge la scelta dell'utente
    syscall

    li $t0, 1
    beq $v0, $t0, sceltaMostra
    li $t0, 2
    beq $v0, $t0, sceltaInserisci
    beq $v0, $zero, esci

    li $v0, 4
    la $a0, messaggioSceltaNo
    syscall
    j main

sceltaMostra:
    jal stampaLibri
    jal stampaUtenti
    jal stampaPrestiti
    j main

sceltaInserisci:
    jal inserisciLibro
    j main

esci:
    li $v0, 4
    la $a0, messaggioUscita
    syscall

    li $v0, 10
    syscall


# =====================================================
# PROCEDURE DI SUPPORTO PER LA STAMPA
#
# stampaLabelInt: $a0 = etichetta, $a1 = numero da stampare
# stampaLabelStr: $a0 = etichetta, $a1 = indirizzo stringa
#
# Usano solo $v0 e $a0, quindi non modificano i registri $t.
# =====================================================

stampaLabelInt:
    li $v0, 4               # Stampa l'etichetta
    syscall
    move $a0, $a1
    li $v0, 1               # Stampa il numero
    syscall
    jr $ra

stampaLabelStr:
    li $v0, 4               # Stampa l'etichetta
    syscall
    move $a0, $a1
    li $v0, 4               # Stampa la stringa
    syscall
    jr $ra


# =====================================================
# PROCEDURA: STAMPA LIBRI
# =====================================================

stampaLibri:

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $v0, 4
    la $a0, titoloLibri
    syscall

    la $t0, libri           # Indirizzo del primo libro
    lw $t1, numLibri        # Numero di libri presenti
    li $t2, 0               # Contatore

cicloLibri:

    beq $t2, $t1, fineLibri

    la $a0, labelID
    lw $a1, 0($t0)
    jal stampaLabelInt

    la $a0, labelTitolo
    lw $a1, 4($t0)
    jal stampaLabelStr

    la $a0, labelAutore
    lw $a1, 8($t0)
    jal stampaLabelStr

    la $a0, labelAnno
    lw $a1, 12($t0)
    jal stampaLabelInt

    la $a0, labelCategoria
    lw $a1, 16($t0)
    jal stampaLabelStr

    la $a0, labelTotali
    lw $a1, 20($t0)
    jal stampaLabelInt

    la $a0, labelDisponibili
    lw $a1, 24($t0)
    jal stampaLabelInt

    la $a0, labelAttivo
    lw $a1, 28($t0)
    jal stampaLabelInt

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    addi $t0, $t0, 32       # Ogni libro occupa 32 byte
    addi $t2, $t2, 1
    j cicloLibri

fineLibri:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# =====================================================
# PROCEDURA: STAMPA UTENTI
# =====================================================

stampaUtenti:

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $v0, 4
    la $a0, titoloUtenti
    syscall

    la $t0, utenti
    lw $t1, numUtenti
    li $t2, 0

cicloUtenti:

    beq $t2, $t1, fineUtenti

    la $a0, labelID
    lw $a1, 0($t0)
    jal stampaLabelInt

    la $a0, labelNome
    lw $a1, 4($t0)
    jal stampaLabelStr

    la $a0, labelCognome
    lw $a1, 8($t0)
    jal stampaLabelStr

    la $a0, labelEta
    lw $a1, 12($t0)
    jal stampaLabelInt

    la $a0, labelAttivo
    lw $a1, 16($t0)
    jal stampaLabelInt

    la $a0, labelPrestitiAttuali
    lw $a1, 20($t0)
    jal stampaLabelInt

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    addi $t0, $t0, 24       # Ogni utente occupa 24 byte
    addi $t2, $t2, 1
    j cicloUtenti

fineUtenti:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# =====================================================
# PROCEDURA: STAMPA PRESTITI
# =====================================================

stampaPrestiti:

    addi $sp, $sp, -4
    sw $ra, 0($sp)

    li $v0, 4
    la $a0, titoloPrestiti
    syscall

    la $t0, prestiti
    lw $t1, numPrestiti
    li $t2, 0

cicloPrestiti:

    beq $t2, $t1, finePrestiti

    la $a0, labelID
    lw $a1, 0($t0)
    jal stampaLabelInt

    la $a0, labelIDUtente
    lw $a1, 4($t0)
    jal stampaLabelInt

    la $a0, labelIDLibro
    lw $a1, 8($t0)
    jal stampaLabelInt

    la $a0, labelGiornoPrestito
    lw $a1, 12($t0)
    jal stampaLabelInt

    la $a0, labelGiornoRestituzione
    lw $a1, 16($t0)
    jal stampaLabelInt

    la $a0, labelRestituito
    lw $a1, 20($t0)
    jal stampaLabelInt

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    addi $t0, $t0, 24       # Ogni prestito occupa 24 byte
    addi $t2, $t2, 1
    j cicloPrestiti

finePrestiti:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# =====================================================
# PROCEDURA: INSERISCI LIBRO
#
# Aggiunge un libro in coda all'array "libri".
# $s0 = indirizzo del record del nuovo libro
# $s1 = offset della casella di testo (indice * 64)
# =====================================================

inserisciLibro:

    addi $sp, $sp, -12
    sw $ra, 8($sp)
    sw $s0, 4($sp)
    sw $s1, 0($sp)

    # Controllo capacita': se il database e' pieno, esce
    lw $t0, numLibri
    li $t1, MAX_LIBRI
    bge $t0, $t1, libriPieni

    # Indirizzo del nuovo record: libri + numLibri * 32
    sll $t1, $t0, 5
    la $s0, libri
    add $s0, $s0, $t1

    # Offset nelle aree di testo: numLibri * 64
    sll $s1, $t0, 6

    # ID assegnato automaticamente: numLibri + 1
    addi $t2, $t0, 1
    sw $t2, 0($s0)

    # --- Titolo ---
    li $v0, 4
    la $a0, messaggioTitolo
    syscall

    la $a0, poolTitoli
    add $a0, $a0, $s1
    sw $a0, 4($s0)          # Salva l'indirizzo della stringa nel record
    li $a1, 64
    li $v0, 8
    syscall
    jal rimuoviNewline

    # --- Autore ---
    li $v0, 4
    la $a0, messaggioAutore
    syscall

    la $a0, poolAutori
    add $a0, $a0, $s1
    sw $a0, 8($s0)
    li $a1, 64
    li $v0, 8
    syscall
    jal rimuoviNewline

    # --- Anno (ripete finche' non e' valido) ---
richiediAnno:
    li $v0, 4
    la $a0, messaggioAnno
    syscall

    li $v0, 5
    syscall

    li $t0, 1
    blt $v0, $t0, annoNonValido
    li $t0, 2100
    bgt $v0, $t0, annoNonValido
    sw $v0, 12($s0)
    j richiediCategoria

annoNonValido:
    li $v0, 4
    la $a0, messaggioAnnoNo
    syscall
    j richiediAnno

    # --- Categoria ---
richiediCategoria:
    li $v0, 4
    la $a0, messaggioCategoria
    syscall

    la $a0, poolCategorie
    add $a0, $a0, $s1
    sw $a0, 16($s0)
    li $a1, 64
    li $v0, 8
    syscall
    jal rimuoviNewline

    # --- Copie (ripete finche' non e' valido) ---
richiediCopie:
    li $v0, 4
    la $a0, messaggioCopie
    syscall

    li $v0, 5
    syscall

    li $t0, 1
    blt $v0, $t0, copieNonValide
    sw $v0, 20($s0)         # Copie totali
    sw $v0, 24($s0)         # All'inizio tutte le copie sono disponibili
    j completaInserimento

copieNonValide:
    li $v0, 4
    la $a0, messaggioCopieNo
    syscall
    j richiediCopie

completaInserimento:
    li $t0, 1
    sw $t0, 28($s0)         # Active flag = 1

    # Aggiorna il numero di libri presenti
    lw $t0, numLibri
    addi $t0, $t0, 1
    sw $t0, numLibri

    # Conferma con l'ID assegnato
    li $v0, 4
    la $a0, messaggioInserito
    syscall

    lw $a0, 0($s0)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    j fineInserisciLibro

libriPieni:
    li $v0, 4
    la $a0, messaggioPieno
    syscall

fineInserisciLibro:
    lw $s1, 0($sp)
    lw $s0, 4($sp)
    lw $ra, 8($sp)
    addi $sp, $sp, 12
    jr $ra


# -----------------------------------------------------
# PROCEDURA: rimuoviNewline
#
# Riceve in $a0 l'indirizzo di una stringa e sostituisce con NUL
# l'eventuale '\n' finale lasciato dalla syscall 8.
# Usa solo $t8, $t9 e $a0.
# -----------------------------------------------------

rimuoviNewline:

cercaNewline:
    lb $t8, 0($a0)
    beq $t8, $zero, fineRimuovi     # Fine stringa: niente da togliere
    li $t9, 10                      # 10 = '\n'
    beq $t8, $t9, tagliaNewline
    addi $a0, $a0, 1
    j cercaNewline

tagliaNewline:
    sb $zero, 0($a0)

fineRimuovi:
    jr $ra
