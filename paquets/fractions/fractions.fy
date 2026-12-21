#@@FRYFRI:PAQUET fractions@@
# ==========================================================================
# FRYFRI — paquet « fractions »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/fractions/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer fractions » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_fractions():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "fractions")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "fractions.fy")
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

installer_fractions()
afficher("Paquet « fractions » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER fractions.fy@@
#| """Paquet fractions : arithmétique exacte sur des couples (numérateur, dénominateur).
#|
#| Utilisation :
#|     importer fractions
#|     afficher(fractions.vers_chaine(fractions.additionner((1, 2), (1, 3))))
#| """
#|
#| de fractions.operations importer pgcd, simplifier, depuis_entier, additionner, soustraire, multiplier, diviser, opposer, inverser, comparer, vers_decimal, vers_chaine, est_egale
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER operations.fy@@
#| """Fractions rationnelles représentées par des couples (numérateur, dénominateur).
#|
#| Toutes les fonctions renvoient une fraction simplifiée avec un dénominateur positif.
#| """
#|
#|
#| def pgcd(a, b):
#|     """Plus grand commun diviseur."""
#|     a = absolu(a)
#|     b = absolu(b)
#|     tantque b != 0:
#|         a, b = b, a % b
#|     retourner a
#|
#|
#| def simplifier(num, den):
#|     """Simplifie une fraction et normalise le signe du dénominateur."""
#|     si den == 0:
#|         lever ErreurDivisionZero("le dénominateur d'une fraction ne peut pas être nul")
#|     si den < 0:
#|         num = -num
#|         den = -den
#|     diviseur = pgcd(num, den)
#|     si diviseur == 0:
#|         retourner (0, 1)
#|     retourner (num // diviseur, den // diviseur)
#|
#|
#| def depuis_entier(n):
#|     """Transforme un entier en fraction."""
#|     retourner (n, 1)
#|
#|
#| def additionner(a, b):
#|     """Additionne deux fractions."""
#|     n1, d1 = a
#|     n2, d2 = b
#|     retourner simplifier(n1 * d2 + n2 * d1, d1 * d2)
#|
#|
#| def soustraire(a, b):
#|     """Soustrait deux fractions."""
#|     n1, d1 = a
#|     n2, d2 = b
#|     retourner simplifier(n1 * d2 - n2 * d1, d1 * d2)
#|
#|
#| def multiplier(a, b):
#|     """Multiplie deux fractions."""
#|     n1, d1 = a
#|     n2, d2 = b
#|     retourner simplifier(n1 * n2, d1 * d2)
#|
#|
#| def diviser(a, b):
#|     """Divise deux fractions ; lève une erreur si b est nulle."""
#|     n1, d1 = a
#|     n2, d2 = b
#|     si n2 == 0:
#|         lever ErreurDivisionZero("division par une fraction nulle")
#|     retourner simplifier(n1 * d2, d1 * n2)
#|
#|
#| def opposer(a):
#|     """Renvoie l'opposé d'une fraction."""
#|     num, den = a
#|     retourner (-num, den)
#|
#|
#| def inverser(a):
#|     """Renvoie l'inverse d'une fraction."""
#|     num, den = a
#|     si num == 0:
#|         lever ErreurDivisionZero("zéro n'a pas d'inverse")
#|     retourner simplifier(den, num)
#|
#|
#| def comparer(a, b):
#|     """Renvoie -1, 0 ou 1 selon que a est inférieure, égale ou supérieure à b."""
#|     n1, d1 = a
#|     n2, d2 = b
#|     gauche = n1 * d2
#|     droite = n2 * d1
#|     si gauche < droite:
#|         retourner -1
#|     si gauche > droite:
#|         retourner 1
#|     retourner 0
#|
#|
#| def vers_decimal(a):
#|     """Valeur décimale d'une fraction."""
#|     num, den = a
#|     retourner num / den
#|
#|
#| def vers_chaine(a):
#|     """Écriture lisible : « 3/4 » ou « 5 » si le dénominateur vaut 1."""
#|     num, den = a
#|     si den == 1:
#|         retourner chaine(num)
#|     retourner chaine(num) + "/" + chaine(den)
#|
#|
#| def est_egale(a, b):
#|     """Vrai si les deux fractions sont égales."""
#|     retourner comparer(a, b) == 0
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
