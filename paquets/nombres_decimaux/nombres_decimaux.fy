#@@FRYFRI:PAQUET nombres_decimaux@@
# ==========================================================================
# FRYFRI — paquet « nombres_decimaux »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/nombres_decimaux/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer nombres_decimaux » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_nombres_decimaux():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "nombres_decimaux")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "nombres_decimaux.fy")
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

installer_nombres_decimaux()
afficher("Paquet « nombres_decimaux » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER nombres_decimaux.fy@@
#| """Paquet nombres_decimaux : calcul décimal exact pour l'argent et les mesures.
#|
#| Inspiré de decimal. Un NombreDecimal stocke un entier et une échelle :
#| la valeur vaut entier / 10^echelle. Les additions, soustractions et
#| multiplications sont exactes, les divisions sont arrondies selon le mode
#| choisi (demi-pair, demi-supérieur, plancher, plafond, troncature).
#|
#| Utilisation :
#|     importer nombres_decimaux
#|     prix = nombres_decimaux.analyser("19.99")
#|     afficher(prix.multiplier(nombres_decimaux.analyser("1.20")).vers_chaine())
#| """
#|
#| import math
#|
#|
#| class NombreDecimal:
#|     """Nombre décimal en base 10, exact, stocké sous forme entier + échelle."""
#|
#|     def __init__(soi, valeur=0, echelle=0):
#|         si type(echelle) != type(0) ou echelle < 0:
#|             lever ErreurValeur("l'échelle doit être un entier positif ou nul")
#|         si estinstance(valeur, NombreDecimal):
#|             soi.entier = valeur.entier
#|             soi.echelle = valeur.echelle
#|         sinonsi type(valeur) == type(""):
#|             analyse = analyser(valeur)
#|             soi.entier = analyse.entier
#|             soi.echelle = analyse.echelle
#|             si echelle > 0:
#|                 soi.arrondir(echelle)
#|         sinonsi type(valeur) == type(0.0):
#|             analyse = analyser(chaine(valeur))
#|             soi.entier = analyse.entier
#|             soi.echelle = analyse.echelle
#|             si echelle > 0:
#|                 soi.arrondir(echelle)
#|         sinonsi type(valeur) == type(0):
#|             # (entier, echelle) est la représentation interne brute : 3 et 1 valent 0.3.
#|             soi.entier = valeur
#|             soi.echelle = echelle
#|         sinon:
#|             lever ErreurType("NombreDecimal attend un entier, un flottant, une chaîne ou un NombreDecimal")
#|
#|     def copier(soi):
#|         retourner NombreDecimal(soi.entier, soi.echelle)
#|
#|     def normaliser(soi):
#|         """Retire les zéros inutiles après la virgule."""
#|         tantque soi.echelle > 0 et soi.entier % 10 == 0:
#|             soi.entier = soi.entier // 10
#|             soi.echelle -= 1
#|         retourner soi
#|
#|     def vers_chaine(soi, decimales=Rien, separateur_milliers=""):
#|         """Représentation texte, avec séparateur de milliers optionnel."""
#|         si type(soi.entier) != type(0):
#|             lever ErreurValeur("nombre décimal invalide")
#|         signe = ""
#|         valeur = soi.entier
#|         si valeur < 0:
#|             signe = "-"
#|             valeur = -valeur
#|         if decimales != Rien:
#|             copie = soi.copier().arrondir(decimales)
#|             valeur = copie.entier
#|             si valeur < 0:
#|                 valeur = -valeur
#|             echelle = copie.echelle
#|         sinon:
#|             echelle = soi.echelle
#|         puiss = 10 ** echelle
#|         partie_entiere = valeur // puiss
#|         reste = valeur % puiss
#|         chiffres = chaine(partie_entiere)
#|         si separateur_milliers != "":
#|             chiffres = _grouper_milliers(chiffres, separateur_milliers)
#|         si echelle == 0:
#|             retourner signe + chiffres
#|         decimales_txt = chaine(reste)
#|         tantque longueur(decimales_txt) < echelle:
#|             decimales_txt = "0" + decimales_txt
#|         retourner signe + chiffres + "." + decimales_txt
#|
#|     def vers_flottant(soi):
#|         retourner soi.entier / (10 ** soi.echelle)
#|
#|     def negatif(soi):
#|         retourner soi.entier < 0
#|
#|     def nul(soi):
#|         retourner soi.entier == 0
#|
#|     def absolu(soi):
#|         valeur = soi.entier
#|         si valeur < 0:
#|             valeur = -valeur
#|         retourner NombreDecimal(valeur, soi.echelle)
#|
#|     def _aligner(soi, autre):
#|         a = soi
#|         b = _en_decimal(autre)
#|         si a.echelle < b.echelle:
#|             a = NombreDecimal(a.entier * (10 ** (b.echelle - a.echelle)), b.echelle)
#|         sinonsi b.echelle < a.echelle:
#|             b = NombreDecimal(b.entier * (10 ** (a.echelle - b.echelle)), a.echelle)
#|         retourner (a, b)
#|
#|     def ajouter(soi, autre):
#|         a, b = soi._aligner(autre)
#|         retourner NombreDecimal(a.entier + b.entier, a.echelle)
#|
#|     def soustraire(soi, autre):
#|         a, b = soi._aligner(autre)
#|         retourner NombreDecimal(a.entier - b.entier, a.echelle)
#|
#|     def multiplier(soi, autre):
#|         b = _en_decimal(autre)
#|         retourner NombreDecimal(soi.entier * b.entier, soi.echelle + b.echelle)
#|
#|     def diviser(soi, autre, echelle=10, mode="demi_pair"):
#|         b = _en_decimal(autre)
#|         si b.entier == 0:
#|             lever ErreurDivisionZero("division par zéro")
#|         si type(echelle) != type(0) ou echelle < 0:
#|             lever ErreurValeur("l'échelle de division doit être un entier positif ou nul")
#|         numerateur = soi.entier * (10 ** (b.echelle + echelle))
#|         denominateur = b.entier * (10 ** soi.echelle)
#|         signe = 1
#|         si numerateur < 0:
#|             signe = -signe
#|             numerateur = -numerateur
#|         si denominateur < 0:
#|             signe = -signe
#|             denominateur = -denominateur
#|         quotient, reste = divmod(numerateur, denominateur)
#|         quotient = _arrondir_division(quotient, reste, denominateur, mode, signe)
#|         retourner NombreDecimal(signe * quotient, echelle)
#|
#|     def arrondir(soi, echelle, mode="demi_pair"):
#|         """Arrondit sur place à l'échelle donnée et renvoie soi."""
#|         si type(echelle) != type(0) or echelle < 0:
#|             lever ErreurValeur("l'échelle doit être un entier positif ou nul")
#|         si echelle == soi.echelle:
#|             retourner soi
#|         si echelle > soi.echelle:
#|             soi.entier = soi.entier * (10 ** (echelle - soi.echelle))
#|             soi.echelle = echelle
#|             retourner soi
#|         difference = soi.echelle - echelle
#|         diviseur = 10 ** difference
#|         signe = 1
#|         valeur = soi.entier
#|         si valeur < 0:
#|             signe = -1
#|             valeur = -valeur
#|         quotient, reste = divmod(valeur, diviseur)
#|         quotient = _arrondir_division(quotient, reste, diviseur, mode, signe)
#|         soi.entier = signe * quotient
#|         soi.echelle = echelle
#|         retourner soi
#|
#|     def quantizer(soi, echelle, mode="demi_pair"):
#|         retourner soi.copier().arrondir(echelle, mode)
#|
#|     def comparer(soi, autre):
#|         a, b = soi._aligner(autre)
#|         si a.entier < b.entier:
#|             retourner -1
#|         si a.entier > b.entier:
#|             retourner 1
#|         retourner 0
#|
#|     def egale(soi, autre):
#|         retourner soi.comparer(autre) == 0
#|
#|     def inferieur(soi, autre):
#|         retourner soi.comparer(autre) < 0
#|
#|     def superieur(soi, autre):
#|         retourner soi.comparer(autre) > 0
#|
#|     def minimum(soi, autre):
#|         si soi.inferieur(autre):
#|             retourner soi.copier()
#|         retourner _en_decimal(autre).copier()
#|
#|     def maximum(soi, autre):
#|         si soi.superieur(autre):
#|             retourner soi.copier()
#|         retourner _en_decimal(autre).copier()
#|
#|     def partager(soi, nombre, echelle=2, mode="demi_pair"):
#|         """Partage en parts presque égales dont la somme vaut exactement soi arrondi."""
#|         si type(nombre) != type(0) or nombre <= 0:
#|             lever ErreurValeur("nombre de parts doit être un entier strictement positif")
#|         total = soi.copier().arrondir(echelle, mode)
#|         unite = 10 ** echelle
#|         signe = 1
#|         valeur = total.entier
#|         si valeur < 0:
#|             signe = -1
#|             valeur = -valeur
#|         base, reste = divmod(valeur, nombre)
#|         parts = []
#|         pour i dans intervalle(nombre):
#|             part = base
#|             si i < reste:
#|                 part += 1
#|             parts.ajouter(NombreDecimal(signe * part, echelle))
#|         retourner parts
#|
#|     def __str__(soi):
#|         retourner soi.vers_chaine()
#|
#|
#| def _grouper_milliers(chiffres, separateur):
#|     morceaux = []
#|     position = longueur(chiffres)
#|     tantque position > 3:
#|         morceaux.inserer(0, chiffres[position - 3:position])
#|         position -= 3
#|     morceaux.inserer(0, chiffres[:position])
#|     retourner separateur.joindre(morceaux)
#|
#|
#| def _arrondir_division(quotient, reste, diviseur, mode, signe=1):
#|     si reste == 0:
#|         retourner quotient
#|     si mode == "troncature":
#|         retourner quotient
#|     si mode == "plancher":
#|         si signe < 0:
#|             retourner quotient + 1
#|         retourner quotient
#|     si mode == "plafond":
#|         si signe < 0:
#|             retourner quotient
#|         retourner quotient + 1
#|     si mode == "demi_superieur":
#|         si reste * 2 >= diviseur:
#|             retourner quotient + 1
#|         retourner quotient
#|     si mode == "demi_pair":
#|         si reste * 2 > diviseur:
#|             retourner quotient + 1
#|         si reste * 2 < diviseur:
#|             retourner quotient
#|         si quotient % 2 == 1:
#|             retourner quotient + 1
#|         retourner quotient
#|     lever ErreurValeur("mode d'arrondi inconnu : " + chaine(mode))
#|
#|
#| def _en_decimal(valeur):
#|     si estinstance(valeur, NombreDecimal):
#|         retourner valeur
#|     retourner NombreDecimal(valeur)
#|
#|
#| def analyser(texte):
#|     """Analyse un texte décimal (point décimal, signe et exposant acceptés)."""
#|     si type(texte) != type(""):
#|         lever ErreurType("analyser attend une chaîne")
#|     propre = texte.supprimer_espaces()
#|     si longueur(propre) == 0:
#|         lever ErreurValeur("nombre décimal vide")
#|     signe = 1
#|     si propre[0] == "-":
#|         signe = -1
#|         propre = propre[1:]
#|     sinonsi propre[0] == "+":
#|         propre = propre[1:]
#|     exposant = 0
#|     position_e = -1
#|     pour i dans intervalle(longueur(propre)):
#|         si propre[i] == "e" ou propre[i] == "E":
#|             si position_e >= 0:
#|                 lever ErreurValeur("plusieurs exposants dans " + texte)
#|             position_e = i
#|     si position_e >= 0:
#|         partie_exp = propre[position_e + 1:]
#|         si longueur(partie_exp) == 0:
#|             lever ErreurValeur("exposant vide dans " + texte)
#|         exposant = entier(partie_exp)
#|         propre = propre[:position_e]
#|     position_point = propre.trouver(".")
#|     si position_point < 0:
#|         chiffres = propre
#|         echelle = 0
#|     sinon:
#|         si propre.trouver(".", position_point + 1) >= 0:
#|             lever ErreurValeur("plusieurs points décimaux dans " + texte)
#|         chiffres = propre[:position_point] + propre[position_point + 1:]
#|         echelle = longueur(propre) - position_point - 1
#|     si longueur(chiffres) == 0:
#|         lever ErreurValeur("chiffres manquants dans " + texte)
#|     valeur = 0
#|     pour c dans chiffres:
#|         code = ordinal(c)
#|         si code < 48 ou code > 57:
#|             lever ErreurValeur("caractère invalide dans le nombre décimal : " + c)
#|         valeur = valeur * 10 + (code - 48)
#|     nouvelle_echelle = echelle - exposant
#|     si nouvelle_echelle < 0:
#|         valeur = valeur * (10 ** (-nouvelle_echelle))
#|         nouvelle_echelle = 0
#|     retourner NombreDecimal(signe * valeur, nouvelle_echelle)
#|
#|
#| def convertir(valeur):
#|     """Convertit un entier, un flottant, une chaîne ou un décimal en NombreDecimal."""
#|     retourner _en_decimal(valeur)
#|
#|
#| def formater(valeur, decimales=Rien, separateur_milliers=""):
#|     retourner _en_decimal(valeur).vers_chaine(decimales, separateur_milliers)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
