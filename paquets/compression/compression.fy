#@@FRYFRI:PAQUET compression@@
# ==========================================================================
# FRYFRI — paquet « compression »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/compression/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer compression » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_compression():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "compression")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "compression.fy")
    si fichiers.existe(ancien):
        fichiers.effacer(ancien)
    si fichiers.existe(dossier):
        fichiers.effacer(dossier)
    fichiers.creer_dossier(dossier)
    courant = Rien
    contenu = []
    pour ligne dans lignes:
        ligne = ligne.remplacer("\r", "")
        si ligne.commencer_par("#@@FRYFRI:FICHIER "):
            morceau = ligne[18:]
            courant = morceau[0:longueur(morceau) - 2]
            contenu = []
        sinonsi ligne == "#@@FRYFRI:FIN_FICHIER@@":
            si courant != Rien:
                cible = fichiers.joindre(dossier, courant)
                parent = fichiers.dossier_parent(cible)
                si non fichiers.existe(parent):
                    fichiers.creer_dossier(parent)
                fichiers.ecrire_texte(cible, "\n".joindre(contenu) + "\n")
                courant = Rien
                contenu = []
        sinonsi courant != Rien:
            si ligne.commencer_par("#| "):
                contenu.append(ligne[3:])
            sinonsi ligne == "#|":
                contenu.append("")
            sinon:
                contenu.append(ligne)

installer_compression()
afficher("Paquet « compression » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER compression.fy@@
#| """Paquet compression : compression sans perte de texte (LZ77 et RLE).
#|
#| Inspiré de zlib, adapté au texte Frython. Le compresseur LZ77 utilise une
#| table de hachage des sous-chaînes de 4 caractères pour trouver rapidement des
#| répétitions proches ; la décompression est linéaire. Le RLE code les suites
#| de caractères identiques.
#|
#| Utilisation :
#|     importer compression
#|     jetons = compression.compresser("abcabcabcabc")
#|     afficher(compression.taux_compression("abcabcabcabc", jetons))
#| """
#|
#|
#| def compresser_rle(texte):
#|     """Compression par plages : liste de paires [nombre, caractère]."""
#|     si type(texte) != type(""):
#|         lever ErreurType("compresser_rle attend une chaîne")
#|     jetons = []
#|     i = 0
#|     n = longueur(texte)
#|     tantque i < n:
#|         c = texte[i]
#|         j = i + 1
#|         tantque j < n et texte[j] == c:
#|             j += 1
#|         jetons.ajouter([j - i, c])
#|         i = j
#|     retourner jetons
#|
#|
#| def decompresser_rle(jetons):
#|     """Décompresse une liste de paires [nombre, caractère]."""
#|     morceaux = []
#|     pour jeton dans jetons:
#|         si type(jeton) != type([]) ou longueur(jeton) != 2:
#|             lever ErreurValeur("jeton RLE invalide")
#|         nombre = jeton[0]
#|         si type(nombre) != type(0) ou nombre < 0:
#|             lever ErreurValeur("nombre RLE invalide")
#|         pour i dans intervalle(nombre):
#|             morceaux.ajouter(jeton[1])
#|     retourner "".joindre(morceaux)
#|
#|
#| def compresser(texte, longueur_min=4, longueur_max=258, fenetre=65535):
#|     """Compresse un texte en jetons : caractère seul ou paire (distance, longueur)."""
#|     si type(texte) != type(""):
#|         lever ErreurType("compresser attend une chaîne")
#|     si longueur_min < 3:
#|         lever ErreurValeur("longueur_min doit être au moins 3")
#|     si longueur_max < longueur_min:
#|         lever ErreurValeur("longueur_max doit être supérieur ou égal à longueur_min")
#|     n = longueur(texte)
#|     jetons = []
#|     dernieres = {}
#|     i = 0
#|     tantque i < n:
#|         meilleure_distance = 0
#|         meilleure_longueur = 0
#|         si i + longueur_min <= n:
#|             cle = texte[i:i + longueur_min]
#|             si cle dans dernieres:
#|                 candidat = dernieres[cle]
#|                 distance = i - candidat
#|                 si distance > 0 et distance <= fenetre:
#|                     maximum = minimum(longueur_max, n - i)
#|                     longueur_trouvee = longueur_min
#|                     tantque longueur_trouvee < maximum et texte[candidat + longueur_trouvee] == texte[i + longueur_trouvee]:
#|                         longueur_trouvee += 1
#|                     meilleure_distance = distance
#|                     meilleure_longueur = longueur_trouvee
#|         si meilleure_longueur >= longueur_min:
#|             jetons.ajouter((meilleure_distance, meilleure_longueur))
#|             fin = i + meilleure_longueur
#|             tantque i < fin:
#|                 si i + longueur_min <= n:
#|                     dernieres[texte[i:i + longueur_min]] = i
#|                 i += 1
#|         sinon:
#|             jetons.ajouter(texte[i])
#|             si i + longueur_min <= n:
#|                 dernieres[texte[i:i + longueur_min]] = i
#|             i += 1
#|     retourner jetons
#|
#|
#| def decompresser(jetons):
#|     """Décompresse une suite de jetons produite par compresser."""
#|     morceaux = []
#|     pour jeton dans jetons:
#|         si type(jeton) == type(""):
#|             si longueur(jeton) != 1:
#|                 lever ErreurValeur("jeton littéral invalide")
#|             morceaux.ajouter(jeton)
#|         sinonsi type(jeton) == type(()):
#|             si longueur(jeton) != 2:
#|                 lever ErreurValeur("jeton de répétition invalide")
#|             distance = jeton[0]
#|             longueur_copie = jeton[1]
#|             si type(distance) != type(0) ou type(longueur_copie) != type(0):
#|                 lever ErreurType("les jetons de répétition doivent contenir deux entiers")
#|             si distance <= 0 ou longueur_copie <= 0 or distance > longueur(morceaux):
#|                 lever ErreurValeur("répétition invalide (distance " + chaine(distance) + ")")
#|             debut = longueur(morceaux) - distance
#|             pour k dans intervalle(longueur_copie):
#|                 morceaux.ajouter(morceaux[debut + k])
#|         sinon:
#|             lever ErreurType("jeton inconnu de type " + type(jeton))
#|     retourner "".joindre(morceaux)
#|
#|
#| def taux_compression(texte, jetons):
#|     """Rapport taille des jetons / taille du texte (plus petit est meilleur)."""
#|     si longueur(texte) == 0:
#|         retourner 0.0
#|     retourner longueur(jetons) / longueur(texte)
#|
#|
#| def compter_jetons(jetons):
#|     """Nombre de littéraux et de répétitions dans une suite de jetons."""
#|     litteraux = 0
#|     repetitions = 0
#|     octets_copies = 0
#|     pour jeton dans jetons:
#|         si type(jeton) == type(""):
#|             litteraux += 1
#|         sinon:
#|             repetitions += 1
#|             octets_copies += jeton[1]
#|     retourner {"litteraux": litteraux, "repetitions": repetitions, "copies": octets_copies}
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
