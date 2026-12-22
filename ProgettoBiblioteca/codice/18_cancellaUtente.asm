# METODO 18
.data

# =====================================================
# MESSAGGI: CANCELLAZIONE LOGICA UTENTE
# =====================================================

msgIDUtenteCancella:    .asciiz "\nInserisci l'ID dell'utente da cancellare: "
msgCancellaNonTrovato:  .asciiz "\nUtente non trovato.\n"
msgUtenteGiaCancellato: .asciiz "\nUtente gia' cancellato.\n"
msgUtenteConPrestiti:   .asciiz "\nImpossibile cancellare: l'utente ha ancora libri in prestito.\n"
msgUtenteCancellato:    .asciiz "\nUtente cancellato correttamente.\n"

.text

# =====================================================
# 18) PROCEDURA: cancellaUtente
#
# Cancellazione logica: imposta a 0 l'active flag
# (offset 16) dell'utente con l'ID indicato.
# Il record resta nel database.
#
#   $t0 = ID inserito
#   $t1 = indirizzo del record utente
#   $t2 = registro di appoggio
# =====================================================

cancellaUtente:

    li $v0, 4
    la $a0, msgIDUtenteCancella
    syscall

    li $v0, 5
    syscall
    move $t0, $v0

    # ID valido: da 1 a numUtenti
    blez $t0, cancellaNonTrovato
    lw $t2, numUtenti
    bgt $t0, $t2, cancellaNonTrovato

    # Record: utenti + (ID - 1) * 24
    addi $t2, $t0, -1
    mul $t2, $t2, 24
    la $t1, utenti
    add $t1, $t1, $t2

    lw $t2, 16($t1)                  # gia' cancellato?
    beqz $t2, cancellaGiaFatto

    lw $t2, 20($t1)                  # prestiti in corso?
    bgtz $t2, cancellaConPrestiti

    sw $zero, 16($t1)                # flag = 0 (eliminato)

    li $v0, 4
    la $a0, msgUtenteCancellato
    syscall
    jr $ra

cancellaNonTrovato:

    li $v0, 4
    la $a0, msgCancellaNonTrovato
    syscall
    jr $ra

cancellaGiaFatto:

    li $v0, 4
    la $a0, msgUtenteGiaCancellato
    syscall
    jr $ra

cancellaConPrestiti:

    li $v0, 4
    la $a0, msgUtenteConPrestiti
    syscall
    jr $ra
