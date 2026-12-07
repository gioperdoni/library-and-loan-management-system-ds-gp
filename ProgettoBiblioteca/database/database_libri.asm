.data

# =====================================================
# CAPACITA' MASSIME DEL DATABASE
# =====================================================
.eqv MAX_LIBRI    50

# =====================================================
# DATABASE: LIBRI
# Ogni libro occupa 32 byte (8 parole da 4 byte).
#
# Struttura:
# 0  = ID
# 4  = Indirizzo titolo
# 8  = Indirizzo autore
# 12 = Anno pubblicazione
# 16 = Indirizzo categoria
# 20 = Copie totali
# 24 = Copie disponibili
# 28 = Active flag (1 = attivo, 0 = eliminato)
# =====================================================

# ==========================================
# GENERI
# ==========================================

genere1: .asciiz "Fantascienza"
genere2: .asciiz "Fantasy"
genere3: .asciiz "Giallo"
genere4: .asciiz "Romanzo storico"
genere5: .asciiz "Romanzo"


# ==========================================
# AUTORI
# ==========================================

autore1: .asciiz "Jules Verne"
autore2: .asciiz "H. G. Wells"
autore3: .asciiz "J. R. R. Tolkien"
autore4: .asciiz "C. S. Lewis"
autore5: .asciiz "Agatha Christie"

autore6: .asciiz "Arthur Conan Doyle"
autore7: .asciiz "Alexandre Dumas"
autore8: .asciiz "Walter Scott"
autore9: .asciiz "James Fenimore Cooper"
autore10: .asciiz "Jane Austen"

autore11: .asciiz "Charlotte Bronte"
autore12: .asciiz "F. Scott Fitzgerald"
autore13: .asciiz "Victor Hugo"


# ==========================================
# TITOLI
# ==========================================

titolo1:  .asciiz "Ventimila leghe sotto i mari"
titolo2:  .asciiz "Viaggio al centro della Terra"
titolo3:  .asciiz "Dalla Terra alla Luna"
titolo4:  .asciiz "La macchina del tempo"

titolo5:  .asciiz "Lo Hobbit"
titolo6:  .asciiz "La compagnia dell'anello"
titolo7:  .asciiz "Le due torri"
titolo8:  .asciiz "Il leone, la strega e l'armadio"

titolo9:  .asciiz "Assassinio sull'Orient Express"
titolo10: .asciiz "Assassinio sul Nilo"
titolo11: .asciiz "Il mastino dei Baskerville"
titolo12: .asciiz "L'assassinio di Roger Ackroyd"

titolo13: .asciiz "I tre moschettieri"
titolo14: .asciiz "Il conte di Montecristo"
titolo15: .asciiz "Ivanhoe"
titolo16: .asciiz "L'ultimo dei Mohicani"

titolo17: .asciiz "Orgoglio e pregiudizio"
titolo18: .asciiz "Jane Eyre"
titolo19: .asciiz "Il grande Gatsby"
titolo20: .asciiz "I miserabili"

.align 2

numLibri: .word 20               # Libri attualmente presenti

# ==========================================
# DATABASE LIBRI - 20 RECORD
# Struttura di ogni record:
# ID, titolo, autore, anno, genere,
# copie totali, copie disponibili, attivo
# ==========================================

.align 2

libri:

# --- FANTASCIENZA ---

.word 1, titolo1, autore1, 1870, genere1, 5, 4, 1
.word 2, titolo2, autore1, 1864, genere1, 4, 4, 1
.word 3, titolo3, autore1, 1865, genere1, 3, 2, 1
.word 4, titolo4, autore2, 1895, genere1, 6, 5, 1

# --- FANTASY ---

.word 5, titolo5, autore3, 1937, genere2, 5, 5, 1
.word 6, titolo6, autore3, 1954, genere2, 4, 4, 1
.word 7, titolo7, autore3, 1954, genere2, 3, 3, 1
.word 8, titolo8, autore4, 1950, genere2, 5, 5, 1

# --- GIALLO ---

.word 9, titolo9, autore5, 1934, genere3, 4, 4, 1
.word 10, titolo10, autore5, 1937, genere3, 3, 3, 1
.word 11, titolo11, autore6, 1902, genere3, 5, 5, 1
.word 12, titolo12, autore5, 1926, genere3, 6, 6, 1

# --- ROMANZO STORICO ---

.word 13, titolo13, autore7, 1844, genere4, 5, 5, 1
.word 14, titolo14, autore7, 1844, genere4, 4, 4, 1
.word 15, titolo15, autore8, 1819, genere4, 3, 3, 1
.word 16, titolo16, autore9, 1826, genere4, 5, 5, 1

# --- ROMANZO ---

.word 17, titolo17, autore10, 1813, genere5, 4, 4, 1
.word 18, titolo18, autore11, 1847, genere5, 5, 5, 1
.word 19, titolo19, autore12, 1925, genere5, 3, 3, 1
.word 20, titolo20, autore13, 1862, genere5, 6, 6, 1

# Spazio per i 30 libri rimanenti: 30 * 32 = 960 byte
.space 960

# Aree di testo per i libri inseriti a runtime: 64 byte per ogni stringa,
# una "casella" per ciascuno dei 50 libri (50 * 64 = 3200 byte per campo).
# Il libro di indice i usa la casella i di ciascun campo.
poolTitoli:     .space 3200
poolAutori:     .space 3200
poolCategorie:  .space 3200