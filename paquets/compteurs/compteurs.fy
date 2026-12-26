#@@FRYFRI:PAQUET compteurs@@
# ==========================================================================
# FRYFRI — paquet « compteurs »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/compteurs/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer compteurs » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_compteurs():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "compteurs")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "compteurs.fy")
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

installer_compteurs()
afficher("Paquet « compteurs » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER compteurs.fy@@
#| """Paquet compteurs : multiensembles et fréquences en Frython pur.
#|
#| Inspiré de collections.Counter. Un Compteur associe chaque élément à son
#| nombre d'occurrences ; les opérations d'ajout, de retrait et de total sont en
#| O(1) ou O(n), et le classement fréquent utilise un tri par clé.
#|
#| Utilisation :
#|     importer compteurs
#|     c = compteurs.compter("abracadabra")
#|     afficher(c.plus_communs(2))
#| """
#|
#|
#| class Compteur:
#|     """Multiensemble : dictionnaire élément -> nombre d'occurrences."""
#|
#|     def __init__(soi, elements=Rien):
#|         soi.donnees = {}
#|         si elements != Rien:
#|             soi.mettre_a_jour(elements)
#|
#|     def ajouter(soi, element, quantite=1):
#|         si type(quantite) != type(0):
#|             lever ErreurType("la quantité doit être un entier")
#|         actuelle = soi.donnees.obtenir(element, 0) + quantite
#|         si actuelle <= 0:
#|             si element dans soi.donnees:
#|                 soi.donnees.extraire(element)
#|         sinon:
#|             soi.donnees[element] = actuelle
#|
#|     def compter(soi, element):
#|         retourner soi.donnees.obtenir(element, 0)
#|
#|     def obtenir(soi, element, defaut=0):
#|         retourner soi.donnees.obtenir(element, defaut)
#|
#|     def contient(soi, element):
#|         retourner element dans soi.donnees
#|
#|     def retirer(soi, element, quantite=1):
#|         soi.ajouter(element, -quantite)
#|
#|     def mettre_a_jour(soi, elements):
#|         si type(elements) == type({}):
#|             pour cle, valeur dans elements.elements():
#|                 soi.ajouter(cle, valeur)
#|             retourner
#|         pour element dans elements:
#|             soi.ajouter(element, 1)
#|
#|     def soustraire(soi, autre):
#|         pour element, quantite dans autre.paires():
#|             soi.ajouter(element, -quantite)
#|
#|     def total(soi):
#|         somme = 0
#|         pour valeur dans soi.donnees.valeurs():
#|             somme += valeur
#|         retourner somme
#|
#|     def cles(soi):
#|         retourner soi.donnees.cles()
#|
#|     def valeurs(soi):
#|         retourner soi.donnees.valeurs()
#|
#|     def paires(soi):
#|         retourner soi.donnees.elements()
#|
#|     def elements(soi):
#|         resultat = []
#|         pour element, quantite dans soi.donnees.elements():
#|             pour i dans intervalle(quantite):
#|                 resultat.ajouter(element)
#|         retourner resultat
#|
#|     def plus_communs(soi, n=Rien):
#|         paires = soi.donnees.elements()
#|         if n != Rien:
#|             si type(n) != type(0):
#|                 lever ErreurType("n doit être un entier")
#|             si n <= 0:
#|                 retourner []
#|             si n < longueur(paires):
#|                 resultat = trier(paires, key=lambda paire: -paire[1])[:n]
#|                 retourner resultat
#|         retourner trier(paires, key=lambda paire: -paire[1])
#|
#|     def moins_communs(soi, n=1):
#|         paires = trier(soi.donnees.elements(), key=lambda paire: paire[1])
#|         retourner paires[:n]
#|
#|     def union(soi, autre):
#|         resultat = Compteur()
#|         pour element, quantite dans soi.donnees.elements():
#|             resultat.ajouter(element, quantite)
#|         pour element, quantite dans autre.paires():
#|             if quantite > resultat.compter(element):
#|                 resultat.ajouter(element, quantite - resultat.compter(element))
#|         retourner resultat
#|
#|     def intersection(soi, autre):
#|         resultat = Compteur()
#|         pour element, quantite dans soi.donnees.elements():
#|             commun = minimum(quantite, autre.compter(element))
#|             si commun > 0:
#|                 resultat.ajouter(element, commun)
#|         retourner resultat
#|
#|     def addition(soi, autre):
#|         resultat = soi.copier()
#|         pour element, quantite dans autre.paires():
#|             resultat.ajouter(element, quantite)
#|         retourner resultat
#|
#|     def soustraction(soi, autre):
#|         resultat = soi.copier()
#|         pour element, quantite dans autre.paires():
#|             resultat.ajouter(element, -quantite)
#|         retourner resultat
#|
#|     def est_vide(soi):
#|         retourner longueur(soi.donnees) == 0
#|
#|     def taille(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def copier(soi):
#|         copie = Compteur()
#|         pour element, quantite dans soi.donnees.elements():
#|             copie.donnees[element] = quantite
#|         retourner copie
#|
#|     def vider(soi):
#|         soi.donnees = {}
#|
#|     def __len__(soi):
#|         retourner longueur(soi.donnees)
#|
#|     def __str__(soi):
#|         retourner "Compteur(" + chaine(soi.donnees) + ")"
#|
#|
#| def compter(elements):
#|     """Construit un Compteur en un seul passage."""
#|     retourner Compteur(elements)
#|
#|
#| def plus_communs(elements, n=3):
#|     """Les n éléments les plus fréquents d'un itérable, avec leur nombre."""
#|     retourner compter(elements).plus_communs(n)
#|
#|
#| def frequences(elements):
#|     """Dictionnaire simple élément -> proportion (entre 0 et 1)."""
#|     c = compter(elements)
#|     total = c.total()
#|     resultat = {}
#|     si total == 0:
#|         retourner resultat
#|     pour element, quantite dans c.paires():
#|         resultat[element] = quantite / total
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
