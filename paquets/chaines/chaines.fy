#@@FRYFRI:PAQUET chaines@@
# ==========================================================================
# FRYFRI — paquet « chaines »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/chaines/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer chaines » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_chaines():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "chaines")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "chaines.fy")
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

installer_chaines()
afficher("Paquet « chaines » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER chaines.fy@@
#| """Paquet chaines : analyse et transformation de textes en français.
#|
#| Utilisation :
#|     importer chaines
#|     afficher(chaines.inverser("Frython"), chaines.slugifier("Déjà vu !"))
#| """
#|
#| de chaines.analyse importer inverser, est_palindrome, compter_mots, compter_voyelles, compter_consonnes, frequences_lettres, mot_le_plus_long, sigle
#| de chaines.transformation importer normaliser_espaces, sans_accents, slugifier, camel_case, serpent_case, repeter, tronquer, censurer, encadrer
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER analyse.fy@@
#| """Analyse de chaînes de caractères en français."""
#|
#| VOYELLES = "aeiouyàâäéèêëîïôöùûüÿæœ"
#|
#|
#| def inverser(texte):
#|     """Renvoie le texte à l'envers."""
#|     retourner texte[::-1]
#|
#|
#| def est_palindrome(texte):
#|     """Vrai si le texte se lit de la même façon dans les deux sens."""
#|     propre = "".joindre([c.minuscule() pour c in texte si c.est_alphanum()])
#|     retourner propre == propre[::-1]
#|
#|
#| def compter_mots(texte):
#|     """Compte les mots séparés par des espaces."""
#|     retourner longueur(texte.diviser())
#|
#|
#| def compter_voyelles(texte):
#|     """Compte les voyelles (accents inclus)."""
#|     total = 0
#|     pour c dans texte.minuscule():
#|         si c dans VOYELLES:
#|             total += 1
#|     retourner total
#|
#|
#| def compter_consonnes(texte):
#|     """Compte les consonnes alphabétiques."""
#|     total = 0
#|     pour c dans texte.minuscule():
#|         si c.est_alpha() et c non dans VOYELLES:
#|             total += 1
#|     retourner total
#|
#|
#| def frequences_lettres(texte):
#|     """Dictionnaire lettre minuscule -> nombre d'occurrences."""
#|     compteurs = {}
#|     pour c dans texte.minuscule():
#|         si c.est_alpha():
#|             compteurs[c] = compteurs.obtenir(c, 0) + 1
#|     retourner compteurs
#|
#|
#| def mot_le_plus_long(texte):
#|     """Renvoie le premier mot le plus long, ou une chaîne vide."""
#|     meilleur = ""
#|     pour mot in texte.diviser():
#|         si longueur(mot) > longueur(meilleur):
#|             meilleur = mot
#|     retourner meilleur
#|
#|
#| def sigle(texte):
#|     """Sigle formé des initiales des mots en majuscules."""
#|     lettres = []
#|     pour mot dans texte.diviser():
#|         si longueur(mot) > 0:
#|             lettres.ajouter(mot[0].majuscule())
#|     retourner "".joindre(lettres)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER transformation.fy@@
#| """Transformations courantes de chaînes de caractères."""
#|
#| ACCENTS = {
#|     "à": "a", "â": "a", "ä": "a", "á": "a", "ã": "a",
#|     "ç": "c",
#|     "é": "e", "è": "e", "ê": "e", "ë": "e",
#|     "í": "i", "ì": "i", "î": "i", "ï": "i",
#|     "ñ": "n",
#|     "ó": "o", "ò": "o", "ô": "o", "ö": "o", "õ": "o",
#|     "ú": "u", "ù": "u", "û": "u", "ü": "u",
#|     "ý": "y", "ÿ": "y",
#|     "œ": "oe", "æ": "ae",
#|     "À": "A", "Â": "A", "Ä": "A", "Á": "A", "Ã": "A",
#|     "Ç": "C",
#|     "É": "E", "È": "E", "Ê": "E", "Ë": "E",
#|     "Í": "I", "Ì": "I", "Î": "I", "Ï": "I",
#|     "Ñ": "N",
#|     "Ó": "O", "Ò": "O", "Ô": "O", "Ö": "O", "Õ": "O",
#|     "Ú": "U", "Ù": "U", "Û": "U", "Ü": "U",
#|     "Ý": "Y", "Ÿ": "Y",
#|     "Œ": "OE", "Æ": "AE",
#| }
#|
#|
#| def normaliser_espaces(texte):
#|     """Réduit les suites d'espaces à un seul espace."""
#|     retourner " ".joindre(texte.diviser())
#|
#|
#| def sans_accents(texte):
#|     """Remplace les lettres accentuées usuelles par leur équivalent ASCII, sans changer la casse."""
#|     resultat = ""
#|     pour c dans texte:
#|         si c dans ACCENTS:
#|             resultat += ACCENTS[c]
#|         sinon:
#|             resultat += c
#|     retourner resultat
#|
#|
#| def slugifier(texte):
#|     """Transforme un texte en identifiant URL en minuscules séparé par des tirets."""
#|     base = sans_accents(texte).minuscule()
#|     morceaux = []
#|     courant = ""
#|     pour c dans base:
#|         si c.est_alphanum():
#|             courant += c
#|         sinonsi longueur(courant) > 0:
#|             morceaux.ajouter(courant)
#|             courant = ""
#|     si longueur(courant) > 0:
#|         morceaux.ajouter(courant)
#|     retourner "-".joindre(morceaux)
#|
#|
#| def camel_case(texte):
#|     """Convertit « texte en français » en « texteEnFrancais »."""
#|     mots = slugifier(texte).diviser("-")
#|     si longueur(mots) == 0:
#|         retourner ""
#|     resultat = mots[0]
#|     pour i dans intervalle(1, longueur(mots)):
#|         mot = mots[i]
#|         si longueur(mot) > 0:
#|             resultat += mot[0].majuscule() + mot[1:]
#|     retourner resultat
#|
#|
#| def serpent_case(texte):
#|     """Convertit un texte en snake_case ASCII."""
#|     retourner "_".joindre(slugifier(texte).diviser("-"))
#|
#|
#| def repeter(texte, n):
#|     """Répète le texte n fois."""
#|     si n < 0:
#|         lever ErreurValeur("le nombre de répétitions doit être positif")
#|     retourner texte * n
#|
#|
#| def tronquer(texte, longueur_max, suffixe="..."):
#|     """Tronque un texte et ajoute un suffixe s'il dépasse la taille maximale."""
#|     si longueur_max < 0:
#|         lever ErreurValeur("la longueur maximale doit être positive")
#|     si longueur(texte) <= longueur_max:
#|         retourner texte
#|     si longueur_max <= longueur(suffixe):
#|         retourner texte[:longueur_max]
#|     retourner texte[:longueur_max - longueur(suffixe)] + suffixe
#|
#|
#| def censurer(texte, mot):
#|     """Remplace toutes les occurrences d'un mot par des astérisques."""
#|     si longueur(mot) == 0:
#|         retourner texte
#|     retourner texte.remplacer(mot, "*" * longueur(mot))
#|
#|
#| def encadrer(texte, largeur=0, caractere="="):
#|     """Encadre un texte entre deux lignes de caractères."""
#|     largeur_texte = longueur(texte)
#|     si largeur > largeur_texte:
#|         largeur_texte = largeur
#|     bord = caractere * (largeur_texte + 4)
#|     marge = largeur_texte - longueur(texte)
#|     gauche = marge // 2
#|     droite = marge - gauche
#|     coeur = " " * gauche + texte + " " * droite
#|     retourner bord + "\n" + caractere + " " + coeur + " " + caractere + "\n" + bord
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
