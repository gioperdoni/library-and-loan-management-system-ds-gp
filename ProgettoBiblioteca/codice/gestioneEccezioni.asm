
# Gestione delle eccezioni

# Problema: se l'utente scrive qualcosa che non e' un numero intero
# (lettere, riga vuota, "11)", ...) la syscall 5 di MARS genera
# un'eccezione "invalid integer input" e il programma termina.

# Soluzione: quando avviene un'eccezione la CPU salta all'indirizzo fisso
# 0x80000180 (segmento kernel). Qui mettiamo il nostro gestore, che:
#   - se l'eccezione e' di tipo syscall (codice 8): stampa un avviso,
#     mette $v0 = -1 e riprende dall'istruzione successiva alla syscall.
#     Tutti i controlli del programma scartano -1 (menu: "Scelta non valida",
#     ID / anno / copie / eta' / giorno: valore richiesto di nuovo);
#   - per qualunque altra eccezione: stampa il codice e termina il programma.

# Registri del coprocessore 0 usati:
# $13 = Cause : i bit 2-6 contengono il codice dell'eccezione (ExcCode)
# $14 = EPC   : indirizzo dell'istruzione che ha causato l'eccezione

# Registri usati: solo $k0 e $k1, riservati al kernel,
# cosi' non modifichiamo i registri del programma interrotto (tranne $v0).

.kdata
messaggioInputNonValido: .asciiz "\nInput non valido: inserire un numero intero.\n"
messaggioEccezione:      .asciiz "\nEccezione non gestita, codice: "
messaggioTerminato:      .asciiz "\nProgramma terminato.\n"

.ktext 0x80000180

    # Lettura del codice dell'eccezione dal registro Cause
    mfc0 $k0, $13            # $k0 = Cause
    srl $k0, $k0, 2          # sposta ExcCode nei bit meno significativi
    andi $k0, $k0, 0x1F      # tiene solo i 5 bit di ExcCode

    # Gestiamo solo le eccezioni della syscall (codice 8)
    li $k1, 8
    bne $k0, $k1, eccezioneNonGestita

    # --- Input non valido nella syscall 5 ---

    move $k1, $a0            # salva $a0 del programma interrotto

    li $v0, 4
    la $a0, messaggioInputNonValido
    syscall

    move $a0, $k1            # ripristina $a0

    li $v0, -1               # valore "non valido": verra' scartato dai controlli

    # Ripresa dall'istruzione successiva alla syscall
    mfc0 $k0, $14            # $k0 = EPC (indirizzo della syscall)
    addiu $k0, $k0, 4        # istruzione successiva (+4 byte)
    mtc0 $k0, $14            # aggiorna EPC
    eret                     # ritorno dall'eccezione: salta a EPC

eccezioneNonGestita:
    # Qualsiasi altra eccezione: messaggio con il codice e fine programma
    li $v0, 4
    la $a0, messaggioEccezione
    syscall

    li $v0, 1
    move $a0, $k0            # codice dell'eccezione
    syscall

    li $v0, 4
    la $a0, messaggioTerminato
    syscall

    li $v0, 10               # termina il programma
    syscall

# Ritorno al segmento di codice normale per eventuali include successivi
.text
