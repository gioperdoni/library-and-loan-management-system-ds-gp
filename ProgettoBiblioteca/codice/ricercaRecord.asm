
.text
# Procedure di supporto: Ricerca di un record per ID

# Usate dai punti 13 e 17 per passare da un ID all'indirizzo del record.
# Sono procedure "foglia" (non chiamano altre procedure) e usano solo
# i registri $t0-$t3: non serve salvare nulla sullo stack.


# trovaLibro
# Input:  $a0 = ID del libro da cercare
# Output: $v0 = indirizzo del record del libro, oppure 0 se non esiste
# (restituisce anche i libri eliminati: il controllo dell'active flag
#  spetta al chiamante)

trovaLibro:
    lw $t0, numLibri         # $t0 = numero di libri presenti
    la $t1, libri            # $t1 = indirizzo del record corrente
    li $t2, 0                # $t2 = indice

cicloTrovaLibro:
    beq $t2, $t0, libroAssente       # controllati tutti: non c'e'

    lw $t3, 0($t1)                   # ID del record (offset 0)
    beq $t3, $a0, libroPresente

    addi $t1, $t1, 32                # record successivo (32 byte)
    addi $t2, $t2, 1
    j cicloTrovaLibro

libroPresente:
    move $v0, $t1                    # restituisce l'indirizzo del record
    jr $ra

libroAssente:
    li $v0, 0                        # 0 = non trovato
    jr $ra


# trovaUtente
# Input:  $a0 = ID dell'utente da cercare
# Output: $v0 = indirizzo del record dell'utente, oppure 0 se non esiste

trovaUtente:
    lw $t0, numUtenti        # $t0 = numero di utenti presenti
    la $t1, utenti           # $t1 = indirizzo del record corrente
    li $t2, 0                # $t2 = indice

cicloTrovaUtente:
    beq $t2, $t0, utenteAssente

    lw $t3, 0($t1)                   # ID del record (offset 0)
    beq $t3, $a0, utentePresente

    addi $t1, $t1, 24                # record successivo (24 byte)
    addi $t2, $t2, 1
    j cicloTrovaUtente

utentePresente:
    move $v0, $t1
    jr $ra

utenteAssente:
    li $v0, 0
    jr $ra
