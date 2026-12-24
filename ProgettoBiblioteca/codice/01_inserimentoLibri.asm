# INSERIMENTO NUOVO LIBRO - metodo 1
.text
inserisciLibro:

    # 1) Verifica dello spazio disponibile
    lw $t0, numLibri #numLibri ->  variabile contenente il numero attuale di libri
    li $t1, MAX_LIBRI #MAX_LIBRI -> variabile il massimo dei libri consentiti

    slt $t2, $t0, $t1 
    beq $t2, $zero, databasePieno # se ci sono troppi libri parte databasePieno

    # 2) Calcolo posizione nuovo record
    sll $t2, $t0, 5 # Indice * 32
    la $t3, libri # libri -> inidirizzo da dove parte l'array 
    add $t3, $t3, $t2 #t3 contiene l'indirizzo del primo record libero

    # 3) Generazione nuovo ID
    addi $t4, $t0, 1 # $t4 contiene il nuovo ID
    sw $t4, 0($t3) # inserisce l'ID in memoria

    # 4) Preparazione spazio di memoria per le stringhe inserite
    sll $t5, $t0, 6 # Indice * 64

    la $t6, poolTitoli
    add $t6, $t6, $t5

    la $t7, poolAutori
    add $t7, $t7, $t5

    la $t8, poolGenere
    add $t8, $t8, $t5

    # 5) Inserimento titolo
    li $v0, 4 
    la $a0, msgTitolo 
    syscall # stampa del messaggio titolo

    li $v0, 8
    move $a0, $t6
    li $a1, 64
    syscall # Legge il testo scritto dall'utente e lo inserisce in memoria

    sw $t6, 4($t3) # Salva l'inidirizzo nella seconda word del record

    # 6) Inserimento autore
    li $v0, 4
    la $a0, msgAutore
    syscall

    li $v0, 8
    move $a0, $t7
    li $a1, 64
    syscall

    sw $t7, 8($t3)

    # 7) Inserimento anno
richiediAnno:

    li $v0, 4
    la $a0, msgAnno
    syscall

    li $v0, 5
    syscall

    blt $v0, 1, annoNonValido
    bgt $v0, 2100, annoNonValido

    sw $v0, 12($t3)
    j richiediCategoria


annoNonValido:

    li $v0, 4
    la $a0, msgAnnoNo
    syscall

    j richiediAnno

    # 8) Inserimento categoria
richiediCategoria:

    li $v0, 4
    la $a0, msgCategoria
    syscall

    li $v0, 8
    move $a0, $t8
    li $a1, 64
    syscall

    sw $t8, 16($t3)

    # 9) Inserimento numero copie
richiediCopie:

    li $v0, 4
    la $a0, msgCopie
    syscall

    li $v0, 5
    syscall

    blez $v0, copieNonValide # Se il numero è minore o uguale a zero

    sw $v0, 20($t3) # Copie totali
    sw $v0, 24($t3) # Copie disponibili

    li $t9, 1
    sw $t9, 28($t3) # Libro attivo

    # 10) Aggiornamento database
    lw $t0, numLibri # Legge il numero attuale di libri
    addi $t0, $t0, 1 # incrementa il contatore di 1 
    sw $t0, numLibri # il nuovo valore viene salvato

    # 11) Conferma inserimento
    li $v0, 4
    la $a0, msgInserito
    syscall

    lw $a0, 0($t3)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, nuovaRiga
    syscall

    jr $ra


copieNonValide:

    li $v0, 4
    la $a0, msgCopieNo
    syscall

    j richiediCopie


# DATABASE PIENO
databasePieno:

    li $v0, 4
    la $a0, msgPieno
    syscall

    jr $ra
