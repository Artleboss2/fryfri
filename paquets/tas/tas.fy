#@@FRYFRI:PAQUET tas@@
# ==========================================================================
# FRYFRI — paquet « tas »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/tas/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer tas » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_tas():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "tas")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "tas.fy")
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

installer_tas()
afficher("Paquet « tas » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER tas.fy@@
#| """Paquet tas : file de priorité binaire (tas min et max).
#|
#| Inspiré de heapq. Un tas binaire garantit ajouter et extraire en O(log n) et
#| la lecture du sommet en O(1), sans trier toute la liste. La construction en
#| tas est en O(n) ; la fonction n_plus_grands garde un tas de taille k en O(n log k).
#|
#| Utilisation :
#|     importer tas
#|     t = tas.Tas([5, 1, 3])
#|     afficher(t.extraire(), t.extraire(), t.extraire())
#| """
#|
#|
#| def _verifier_comparable(a, b):
#|     essayer:
#|         a < b
#|     sauf Erreur:
#|         lever ErreurType("les éléments d'un tas doivent être comparables entre eux")
#|
#|
#| class Tas:
#|     """Tas min ou max (maximum=Vrai) stocké dans une liste."""
#|
#|     def __init__(soi, elements=Rien, maximum=Faux):
#|         soi.maximum = maximum
#|         soi.donnees = []
#|         si elements != Rien:
#|             pour valeur dans elements:
#|                 soi.donnees.ajouter(valeur)
#|             soi.tasifier()
#|
#|     def _avant(soi, a, b):
#|         si soi.maximum:
#|             retourner a > b
#|         retourner a < b
#|
#|     def taille(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def est_vide(soi):
#|         retourner longueur(soi.donnees) == 0
#|
#|     def sommet(soi):
#|         si longueur(soi.donnees) == 0:
#|             lever ErreurIndex("tas vide")
#|         retourner soi.donnees[0]
#|
#|     def _monter(soi, i):
#|         donnees = soi.donnees
#|         tantque i > 0:
#|             parent = (i - 1) // 2
#|             si soi._avant(donnees[parent], donnees[i]):
#|                 retourner
#|             temporaire = donnees[parent]
#|             donnees[parent] = donnees[i]
#|             donnees[i] = temporaire
#|             i = parent
#|
#|     def _descendre(soi, i):
#|         donnees = soi.donnees
#|         n = longueur(donnees)
#|         tantque Vrai:
#|             gauche = 2 * i + 1
#|             si gauche >= n:
#|                 retourner
#|             meilleur = gauche
#|             droite = gauche + 1
#|             si droite < n et soi._avant(donnees[droite], donnees[gauche]):
#|                 meilleur = droite
#|             si soi._avant(donnees[i], donnees[meilleur]) ou donnees[i] == donnees[meilleur]:
#|                 retourner
#|             temporaire = donnees[i]
#|             donnees[i] = donnees[meilleur]
#|             donnees[meilleur] = temporaire
#|             i = meilleur
#|
#|     def ajouter(soi, valeur):
#|         soi.donnees.ajouter(valeur)
#|         soi._monter(longueur(soi.donnees) - 1)
#|         retourner soi
#|
#|     def extraire(soi):
#|         donnees = soi.donnees
#|         n = longueur(donnees)
#|         si n == 0:
#|             lever ErreurIndex("extraire d'un tas vide")
#|         sommet = donnees[0]
#|         dernier = donnees.extraire()
#|         si n > 1:
#|             donnees[0] = dernier
#|             soi._descendre(0)
#|         retourner sommet
#|
#|     def remplacer(soi, valeur):
#|         si longueur(soi.donnees) == 0:
#|             lever ErreurIndex("remplacer sur un tas vide")
#|         ancien = soi.donnees[0]
#|         soi.donnees[0] = valeur
#|         soi._descendre(0)
#|         retourner ancien
#|
#|     def ajouter_extraire(soi, valeur):
#|         si longueur(soi.donnees) == 0:
#|             retourner valeur
#|         si soi._avant(valeur, soi.donnees[0]):
#|             retourner valeur
#|         ancien = soi.donnees[0]
#|         soi.donnees[0] = valeur
#|         soi._descendre(0)
#|         retourner ancien
#|
#|     def tasifier(soi):
#|         i = longueur(soi.donnees) // 2 - 1
#|         tantque i >= 0:
#|             soi._descendre(i)
#|             i -= 1
#|         retourner soi
#|
#|     def vider(soi):
#|         soi.donnees = []
#|
#|     def copier(soi):
#|         retourner Tas(soi.donnees, soi.maximum)
#|
#|     def elements_tries(soi):
#|         copie = soi.copier()
#|         resultat = []
#|         tantque non copie.est_vide():
#|             resultat.ajouter(copie.extraire())
#|         retourner resultat
#|
#|     def __len__(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def __str__(soi):
#|         retourner "Tas(" + chaine(soi.donnees) + ")"
#|
#|
#| def tasifier(elements):
#|     """Construit un tas min en O(n) et le renvoie sous forme de liste."""
#|     retourner Tas(elements).donnees
#|
#|
#| def tri_tas(elements, inverse=Faux):
#|     """Tri par tas en O(n log n), sans récursion."""
#|     t = Tas(elements, inverse)
#|     retourner t.elements_tries()
#|
#|
#| def n_plus_grands(elements, n):
#|     """Les n plus grands éléments triés du plus grand au plus petit, en O(N log n)."""
#|     si type(n) != type(0):
#|         lever ErreurType("n doit être un entier")
#|     si n <= 0:
#|         retourner []
#|     t = Tas(Rien, Faux)
#|     pour valeur dans elements:
#|         si t.taille() < n:
#|             t.ajouter(valeur)
#|         sinonsi valeur > t.sommet():
#|             t.remplacer(valeur)
#|     retourner t.elements_tries()[::-1]
#|
#|
#| def n_plus_petits(elements, n):
#|     """Les n plus petits éléments triés du plus petit au plus grand, en O(N log n)."""
#|     si type(n) != type(0):
#|         lever ErreurType("n doit être un entier")
#|     si n <= 0:
#|         retourner []
#|     t = Tas(Rien, Vrai)
#|     pour valeur dans elements:
#|         si t.taille() < n:
#|             t.ajouter(valeur)
#|         sinonsi valeur < t.sommet():
#|             t.remplacer(valeur)
#|     retourner t.elements_tries()[::-1]
#|
#|
#| def fusionner(listes):
#|     """Fusionne des listes déjà triées en une seule liste triée, en O(N log k)."""
#|     t = Tas(Rien, Faux)
#|     listes = liste(listes)
#|     k = longueur(listes)
#|     pour i dans intervalle(k):
#|         liste_i = listes[i]
#|         si longueur(liste_i) > 0:
#|             t.ajouter((liste_i[0], i, 0))
#|     resultat = []
#|     tantque non t.est_vide():
#|         valeur, i, position = t.extraire()
#|         resultat.ajouter(valeur)
#|         suivante = position + 1
#|         si suivante < longueur(listes[i]):
#|             t.ajouter((listes[i][suivante], i, suivante))
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
