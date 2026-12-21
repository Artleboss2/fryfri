#@@FRYFRI:PAQUET structures@@
# ==========================================================================
# FRYFRI — paquet « structures »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/structures/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer structures » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_structures():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "structures")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "structures.fy")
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

installer_structures()
afficher("Paquet « structures » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER structures.fy@@
#| """Paquet structures : pile, file et liste chaînée.
#|
#| Utilisation :
#|     importer structures
#|     p = structures.Pile()
#|     p.empiler(42)
#|     afficher(p.depiler())
#| """
#|
#| de structures.pile importer Pile
#| de structures.file importer File
#| de structures.liste_chainee importer Noeud, ListeChainee
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER file.fy@@
#| """File (FIFO) implémentée avec une liste Frython."""
#|
#|
#| class File:
#|     """Structure de données premier entré, premier sorti."""
#|
#|     def __init__(soi):
#|         soi.donnees = []
#|
#|     def enfiler(soi, valeur):
#|         """Ajoute une valeur à la fin de la file."""
#|         soi.donnees.ajouter(valeur)
#|
#|     def defiler(soi):
#|         """Retire et renvoie la valeur en tête de file."""
#|         si soi.est_vide():
#|             lever ErreurIndex("impossible de défiler une file vide")
#|         retourner soi.donnees.extraire(0)
#|
#|     def tete(soi):
#|         """Renvoie la valeur en tête sans la retirer."""
#|         si soi.est_vide():
#|             lever ErreurIndex("la file est vide")
#|         retourner soi.donnees[0]
#|
#|     def est_vide(soi):
#|         """Vrai si la file ne contient aucune valeur."""
#|         retourner longueur(soi.donnees) == 0
#|
#|     def taille(soi):
#|         """Nombre d'éléments dans la file."""
#|         retourner longueur(soi.donnees)
#|
#|     def vider(soi):
#|         """Vide la file."""
#|         soi.donnees = []
#|
#|     def vers_liste(soi):
#|         """Liste des éléments dans l'ordre d'arrivée."""
#|         retourner soi.donnees.copier()
#|
#|     def __len__(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def __str__(soi):
#|         retourner "File(" + chaine(soi.donnees) + ")"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER liste_chainee.fy@@
#| """Liste simplement chaînée et nœud."""
#|
#|
#| class Noeud:
#|     """Un maillon de liste chaînée."""
#|
#|     def __init__(soi, valeur, suivant=Rien):
#|         soi.valeur = valeur
#|         soi.suivant = suivant
#|
#|
#| class ListeChainee:
#|     """Liste simplement chaînée avec ajout en tête et en fin."""
#|
#|     def __init__(soi):
#|         soi.tete = Rien
#|         soi.taille = 0
#|
#|     def est_vide(soi):
#|         """Vrai si la liste ne contient aucun nœud."""
#|         retourner soi.tete == Rien
#|
#|     def longueur(soi):
#|         """Nombre d'éléments de la liste."""
#|         retourner soi.taille
#|
#|     def ajouter(soi, valeur):
#|         """Ajoute une valeur en tête de liste."""
#|         soi.tete = Noeud(valeur, soi.tete)
#|         soi.taille += 1
#|
#|     def ajouter_fin(soi, valeur):
#|         """Ajoute une valeur à la fin de la liste."""
#|         nouveau = Noeud(valeur)
#|         si soi.tete == Rien:
#|             soi.tete = nouveau
#|         sinon:
#|             courant = soi.tete
#|             tantque courant.suivant != Rien:
#|                 courant = courant.suivant
#|             courant.suivant = nouveau
#|         soi.taille += 1
#|
#|     def contient(soi, valeur):
#|         """Vrai si la valeur figure dans la liste."""
#|         courant = soi.tete
#|         tantque courant != Rien:
#|             si courant.valeur == valeur:
#|                 retourner Vrai
#|             courant = courant.suivant
#|         retourner Faux
#|
#|     def retirer(soi, valeur):
#|         """Retire la première occurrence de la valeur ; renvoie Vrai si trouvée."""
#|         si soi.tete == Rien:
#|             retourner Faux
#|         si soi.tete.valeur == valeur:
#|             soi.tete = soi.tete.suivant
#|             soi.taille -= 1
#|             retourner Vrai
#|         precedent = soi.tete
#|         courant = soi.tete.suivant
#|         tantque courant != Rien:
#|             si courant.valeur == valeur:
#|                 precedent.suivant = courant.suivant
#|                 soi.taille -= 1
#|                 retourner Vrai
#|             precedent = courant
#|             courant = courant.suivant
#|         retourner Faux
#|
#|     def vers_liste(soi):
#|         """Renvoie une liste Frython des éléments dans l'ordre."""
#|         resultat = []
#|         courant = soi.tete
#|         tantque courant != Rien:
#|             resultat.ajouter(courant.valeur)
#|             courant = courant.suivant
#|         retourner resultat
#|
#|     def inverser(soi):
#|         """Inverse la liste sur place."""
#|         precedent = Rien
#|         courant = soi.tete
#|         tantque courant != Rien:
#|             suivant = courant.suivant
#|             courant.suivant = precedent
#|             precedent = courant
#|             courant = suivant
#|         soi.tete = precedent
#|
#|     def __len__(soi):
#|         retourner soi.taille
#|
#|     def __str__(soi):
#|         retourner " -> ".joindre([chaine(v) pour v dans soi.vers_liste()])
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER pile.fy@@
#| """Pile (LIFO) implémentée avec une liste Frython."""
#|
#|
#| class Pile:
#|     """Structure de données dernier entré, premier sorti."""
#|
#|     def __init__(soi):
#|         soi.donnees = []
#|
#|     def empiler(soi, valeur):
#|         """Ajoute une valeur au sommet."""
#|         soi.donnees.ajouter(valeur)
#|
#|     def depiler(soi):
#|         """Retire et renvoie la valeur du sommet."""
#|         si soi.est_vide():
#|             lever ErreurIndex("impossible de dépiler une pile vide")
#|         retourner soi.donnees.extraire()
#|
#|     def sommet(soi):
#|         """Renvoie le sommet sans le retirer."""
#|         si soi.est_vide():
#|             lever ErreurIndex("la pile est vide")
#|         retourner soi.donnees[-1]
#|
#|     def est_vide(soi):
#|         """Vrai si la pile ne contient aucune valeur."""
#|         retourner longueur(soi.donnees) == 0
#|
#|     def taille(soi):
#|         """Nombre d'éléments dans la pile."""
#|         retourner longueur(soi.donnees)
#|
#|     def vider(soi):
#|         """Vide la pile."""
#|         soi.donnees = []
#|
#|     def vers_liste(soi):
#|         """Liste des éléments du bas vers le haut."""
#|         retourner soi.donnees.copier()
#|
#|     def __len__(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def __str__(soi):
#|         retourner "Pile(" + chaine(soi.donnees) + ")"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
