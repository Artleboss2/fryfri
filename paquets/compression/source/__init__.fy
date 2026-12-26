"""Paquet compression : compression sans perte de texte (LZ77 et RLE).

Inspiré de zlib, adapté au texte Frython. Le compresseur LZ77 utilise une
table de hachage des sous-chaînes de 4 caractères pour trouver rapidement des
répétitions proches ; la décompression est linéaire. Le RLE code les suites
de caractères identiques.

Utilisation :
    importer compression
    jetons = compression.compresser("abcabcabcabc")
    afficher(compression.taux_compression("abcabcabcabc", jetons))
"""


def compresser_rle(texte):
    """Compression par plages : liste de paires [nombre, caractère]."""
    si type(texte) != type(""):
        lever ErreurType("compresser_rle attend une chaîne")
    jetons = []
    i = 0
    n = longueur(texte)
    tantque i < n:
        c = texte[i]
        j = i + 1
        tantque j < n et texte[j] == c:
            j += 1
        jetons.ajouter([j - i, c])
        i = j
    retourner jetons


def decompresser_rle(jetons):
    """Décompresse une liste de paires [nombre, caractère]."""
    morceaux = []
    pour jeton dans jetons:
        si type(jeton) != type([]) ou longueur(jeton) != 2:
            lever ErreurValeur("jeton RLE invalide")
        nombre = jeton[0]
        si type(nombre) != type(0) ou nombre < 0:
            lever ErreurValeur("nombre RLE invalide")
        pour i dans intervalle(nombre):
            morceaux.ajouter(jeton[1])
    retourner "".joindre(morceaux)


def compresser(texte, longueur_min=4, longueur_max=258, fenetre=65535):
    """Compresse un texte en jetons : caractère seul ou paire (distance, longueur)."""
    si type(texte) != type(""):
        lever ErreurType("compresser attend une chaîne")
    si longueur_min < 3:
        lever ErreurValeur("longueur_min doit être au moins 3")
    si longueur_max < longueur_min:
        lever ErreurValeur("longueur_max doit être supérieur ou égal à longueur_min")
    n = longueur(texte)
    jetons = []
    dernieres = {}
    i = 0
    tantque i < n:
        meilleure_distance = 0
        meilleure_longueur = 0
        si i + longueur_min <= n:
            cle = texte[i:i + longueur_min]
            si cle dans dernieres:
                candidat = dernieres[cle]
                distance = i - candidat
                si distance > 0 et distance <= fenetre:
                    maximum = minimum(longueur_max, n - i)
                    longueur_trouvee = longueur_min
                    tantque longueur_trouvee < maximum et texte[candidat + longueur_trouvee] == texte[i + longueur_trouvee]:
                        longueur_trouvee += 1
                    meilleure_distance = distance
                    meilleure_longueur = longueur_trouvee
        si meilleure_longueur >= longueur_min:
            jetons.ajouter((meilleure_distance, meilleure_longueur))
            fin = i + meilleure_longueur
            tantque i < fin:
                si i + longueur_min <= n:
                    dernieres[texte[i:i + longueur_min]] = i
                i += 1
        sinon:
            jetons.ajouter(texte[i])
            si i + longueur_min <= n:
                dernieres[texte[i:i + longueur_min]] = i
            i += 1
    retourner jetons


def decompresser(jetons):
    """Décompresse une suite de jetons produite par compresser."""
    morceaux = []
    pour jeton dans jetons:
        si type(jeton) == type(""):
            si longueur(jeton) != 1:
                lever ErreurValeur("jeton littéral invalide")
            morceaux.ajouter(jeton)
        sinonsi type(jeton) == type(()):
            si longueur(jeton) != 2:
                lever ErreurValeur("jeton de répétition invalide")
            distance = jeton[0]
            longueur_copie = jeton[1]
            si type(distance) != type(0) ou type(longueur_copie) != type(0):
                lever ErreurType("les jetons de répétition doivent contenir deux entiers")
            si distance <= 0 ou longueur_copie <= 0 or distance > longueur(morceaux):
                lever ErreurValeur("répétition invalide (distance " + chaine(distance) + ")")
            debut = longueur(morceaux) - distance
            pour k dans intervalle(longueur_copie):
                morceaux.ajouter(morceaux[debut + k])
        sinon:
            lever ErreurType("jeton inconnu de type " + type(jeton))
    retourner "".joindre(morceaux)


def taux_compression(texte, jetons):
    """Rapport taille des jetons / taille du texte (plus petit est meilleur)."""
    si longueur(texte) == 0:
        retourner 0.0
    retourner longueur(jetons) / longueur(texte)


def compter_jetons(jetons):
    """Nombre de littéraux et de répétitions dans une suite de jetons."""
    litteraux = 0
    repetitions = 0
    octets_copies = 0
    pour jeton dans jetons:
        si type(jeton) == type(""):
            litteraux += 1
        sinon:
            repetitions += 1
            octets_copies += jeton[1]
    retourner {"litteraux": litteraux, "repetitions": repetitions, "copies": octets_copies}
