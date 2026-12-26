#@@FRYFRI:PAQUET collections_triees@@
# ==========================================================================
# FRYFRI — paquet « collections_triees »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/collections_triees/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer collections_triees » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_collections_triees():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "collections_triees")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "collections_triees.fy")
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

installer_collections_triees()
afficher("Paquet « collections_triees » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER collections_triees.fy@@
#| """Paquet collections_triees : listes, ensembles et dictionnaires toujours triés.
#|
#| Inspiré de sortedcontainers. Une SortedList est découpée en blocs triés de
#| taille bornée : l'insertion coûte O(taille du bloc + nombre de blocs), soit
#| beaucoup moins qu'un décalage de toute la liste sur de grands volumes.
#|
#| Utilisation :
#|     importer collections_triees
#|     l = collections_triees.ListeTriee([5, 1, 3])
#|     l.ajouter(2)
#|     afficher(l.elements())
#| """
#|
#| _TAILLE_BLOC = 512
#|
#|
#| def _recherche_gauche(liste_triee, valeur):
#|     gauche = 0
#|     droite = longueur(liste_triee)
#|     tantque gauche < droite:
#|         milieu = (gauche + droite) // 2
#|         si liste_triee[milieu] < valeur:
#|             gauche = milieu + 1
#|         sinon:
#|             droite = milieu
#|     retourner gauche
#|
#|
#| def _recherche_droite(liste_triee, valeur):
#|     gauche = 0
#|     droite = longueur(liste_triee)
#|     tantque gauche < droite:
#|         milieu = (gauche + droite) // 2
#|         si valeur < liste_triee[milieu]:
#|             droite = milieu
#|         sinon:
#|             gauche = milieu + 1
#|     retourner gauche
#|
#|
#| class ListeTriee:
#|     """Liste triée par blocs, avec doublons autorisés."""
#|
#|     def __init__(soi, elements=Rien, taille_bloc=_TAILLE_BLOC):
#|         si type(taille_bloc) != type(0) ou taille_bloc < 16:
#|             lever ErreurValeur("taille_bloc doit être un entier supérieur ou égal à 16")
#|         soi.taille_bloc = taille_bloc
#|         soi.blocs = []
#|         soi.total = 0
#|         si elements != Rien:
#|             soi.construire(elements)
#|
#|     def construire(soi, elements):
#|         donnees = trier(liste(elements))
#|         soi.blocs = []
#|         soi.total = longueur(donnees)
#|         moitie = soi.taille_bloc // 2
#|         i = 0
#|         tantque i < longueur(donnees):
#|             soi.blocs.ajouter(donnees[i:i + moitie])
#|             i += moitie
#|
#|     def _bloc_gauche(soi, valeur):
#|         blocs = soi.blocs
#|         if longueur(blocs) == 0:
#|             retourner 0
#|         gauche = 0
#|         droite = longueur(blocs)
#|         tantque gauche < droite:
#|             milieu = (gauche + droite) // 2
#|             si blocs[milieu][longueur(blocs[milieu]) - 1] < valeur:
#|                 gauche = milieu + 1
#|             sinon:
#|                 droite = milieu
#|         si gauche >= longueur(blocs):
#|             retourner longueur(blocs) - 1
#|         retourner gauche
#|
#|     def ajouter(soi, valeur):
#|         si longueur(soi.blocs) == 0:
#|             soi.blocs.ajouter([valeur])
#|             soi.total = 1
#|             retourner
#|         i = soi._bloc_gauche(valeur)
#|         bloc = soi.blocs[i]
#|         position = _recherche_droite(bloc, valeur)
#|         bloc.inserer(position, valeur)
#|         soi.total += 1
#|         si longueur(bloc) > soi.taille_bloc * 2:
#|             milieu = longueur(bloc) // 2
#|             second = bloc[milieu:]
#|             soi.blocs[i] = bloc[:milieu]
#|             soi.blocs.inserer(i + 1, second)
#|
#|     def etendre(soi, elements):
#|         pour element dans elements:
#|             soi.ajouter(element)
#|
#|     def _position(soi, valeur, droite=Faux):
#|         blocs = soi.blocs
#|         if longueur(blocs) == 0:
#|             retourner (0, 0, 0)
#|         gauche = 0
#|         droite_bloc = longueur(blocs)
#|         tantque gauche < droite_bloc:
#|             milieu = (gauche + droite_bloc) // 2
#|             dernier = blocs[milieu][longueur(blocs[milieu]) - 1]
#|             si droite:
#|                 si dernier <= valeur:
#|                     gauche = milieu + 1
#|                 sinon:
#|                     droite_bloc = milieu
#|             sinon:
#|                 si dernier < valeur:
#|                     gauche = milieu + 1
#|                 sinon:
#|                     droite_bloc = milieu
#|         si gauche >= longueur(blocs):
#|             retourner (longueur(blocs), 0, soi.total)
#|         i = gauche
#|         bloc = blocs[i]
#|         if droite:
#|             position = _recherche_droite(bloc, valeur)
#|         sinon:
#|             position = _recherche_gauche(bloc, valeur)
#|         depart = 0
#|         pour j dans intervalle(i):
#|             depart += longueur(blocs[j])
#|         retourner (i, position, depart + position)
#|
#|     def indice_gauche(soi, valeur):
#|         retourner soi._position(valeur, Faux)[2]
#|
#|     def indice_droite(soi, valeur):
#|         retourner soi._position(valeur, Vrai)[2]
#|
#|     def contient(soi, valeur):
#|         si longueur(soi.blocs) == 0:
#|             retourner Faux
#|         i, position, _ = soi._position(valeur, Faux)
#|         si i >= longueur(soi.blocs):
#|             retourner Faux
#|         bloc = soi.blocs[i]
#|         retourner position < longueur(bloc) et bloc[position] == valeur
#|
#|     def indice(soi, valeur):
#|         si non soi.contient(valeur):
#|             retourner -1
#|         retourner soi._position(valeur, Faux)[2]
#|
#|     def compter(soi, valeur):
#|         retourner soi.indice_droite(valeur) - soi.indice_gauche(valeur)
#|
#|     def _retirer_bloc(soi, i, position):
#|         bloc = soi.blocs[i]
#|         valeur = bloc.extraire(position)
#|         soi.total -= 1
#|         si longueur(bloc) == 0:
#|             soi.blocs.extraire(i)
#|         retourner valeur
#|
#|     def retirer(soi, valeur):
#|         si non soi.contient(valeur):
#|             retourner Faux
#|         i, position, _ = soi._position(valeur, Faux)
#|         soi._retirer_bloc(i, position)
#|         retourner Vrai
#|
#|     def extraire(soi, indice):
#|         si type(indice) != type(0):
#|             lever ErreurType("l'indice doit être un entier")
#|         si indice < 0:
#|             indice += soi.total
#|         si indice < 0 ou indice >= soi.total:
#|             lever ErreurIndex("indice hors limites (" + chaine(indice) + ")")
#|         reste = indice
#|         pour i dans intervalle(longueur(soi.blocs)):
#|             longueur_bloc = longueur(soi.blocs[i])
#|             si reste < longueur_bloc:
#|                 retourner soi._retirer_bloc(i, reste)
#|             reste -= longueur_bloc
#|         lever ErreurIndex("indice introuvable")
#|
#|     def obtenir(soi, indice):
#|         si type(indice) != type(0):
#|             lever ErreurType("l'indice doit être un entier")
#|         if indice < 0:
#|             indice += soi.total
#|         si indice < 0 ou indice >= soi.total:
#|             lever ErreurIndex("indice hors limites (" + chaine(indice) + ")")
#|         reste = indice
#|         pour bloc dans soi.blocs:
#|             si reste < longueur(bloc):
#|                 retourner bloc[reste]
#|             reste -= longueur(bloc)
#|         lever ErreurIndex("indice introuvable")
#|
#|     def elements(soi):
#|         resultat = []
#|         pour bloc dans soi.blocs:
#|             pour valeur dans bloc:
#|                 resultat.ajouter(valeur)
#|         retourner resultat
#|
#|     def tranche(soi, debut=0, fin=Rien):
#|         if fin == Rien:
#|             fin = soi.total
#|         if debut < 0:
#|             debut += soi.total
#|         if fin < 0:
#|             fin += soi.total
#|         if debut < 0:
#|             debut = 0
#|         if fin > soi.total:
#|             fin = soi.total
#|         resultat = []
#|         if fin <= debut:
#|             retourner resultat
#|         position = 0
#|         pour bloc dans soi.blocs:
#|             fin_bloc = position + longueur(bloc)
#|             if fin_bloc > debut et position < fin:
#|                 d = maximum(0, debut - position)
#|                 f = minimum(longueur(bloc), fin - position)
#|                 pour j dans intervalle(d, f):
#|                     resultat.ajouter(bloc[j])
#|             position = fin_bloc
#|         retourner resultat
#|
#|     def plage(soi, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|         if bas_inclus:
#|             debut = soi.indice_gauche(bas)
#|         sinon:
#|             debut = soi.indice_droite(bas)
#|         if haut_inclus:
#|             fin = soi.indice_droite(haut)
#|         sinon:
#|             fin = soi.indice_gauche(haut)
#|         si fin <= debut:
#|             retourner []
#|         retourner soi.tranche(debut, fin)
#|
#|     def taille(soi):
#|         retourner soi.total
#|
#|     def est_vide(soi):
#|         retourner soi.total == 0
#|
#|     def vider(soi):
#|         soi.blocs = []
#|         soi.total = 0
#|
#|     def copier(soi):
#|         retourner ListeTriee(soi.elements(), soi.taille_bloc)
#|
#|     def __len__(soi):
#|         retourner soi.total
#|
#|     def __str__(soi):
#|         retourner "ListeTriee(" + chaine(soi.total) + ")"
#|
#|
#| class EnsembleTrie:
#|     """Ensemble trié sans doublons, appuyé sur ListeTriee."""
#|
#|     def __init__(soi, elements=Rien):
#|         soi.liste = ListeTriee()
#|         si elements != Rien:
#|             pour element dans elements:
#|                 soi.ajouter(element)
#|
#|     def ajouter(soi, valeur):
#|         si soi.liste.contient(valeur):
#|             retourner Faux
#|         soi.liste.ajouter(valeur)
#|         retourner Vrai
#|
#|     def retirer(soi, valeur):
#|         retourner soi.liste.retirer(valeur)
#|
#|     def contient(soi, valeur):
#|         retourner soi.liste.contient(valeur)
#|
#|     def elements(soi):
#|         retourner soi.liste.elements()
#|
#|     def plage(soi, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|         retourner soi.liste.plage(bas, haut, bas_inclus, haut_inclus)
#|
#|     def union(soi, autre):
#|         resultat = EnsembleTrie(soi.elements())
#|         pour valeur dans autre:
#|             resultat.ajouter(valeur)
#|         retourner resultat
#|
#|     def intersection(soi, autre):
#|         resultat = EnsembleTrie()
#|         pour valeur dans autre:
#|             si soi.contient(valeur):
#|                 resultat.ajouter(valeur)
#|         retourner resultat
#|
#|     def taille(soi):
#|         retourner soi.liste.taille()
#|
#|     def __len__(soi):
#|         retourner soi.liste.taille()
#|
#|
#| class DictionnaireTrie:
#|     """Dictionnaire dont les clés sont parcourues dans l'ordre trié."""
#|
#|     def __init__(soi, donnees=Rien):
#|         soi.cles_triees = ListeTriee()
#|         soi.valeurs = {}
#|         si donnees != Rien:
#|             paires = donnees
#|             si type(donnees) == type({}):
#|                 paires = donnees.elements()
#|             pour cle, valeur dans paires:
#|                 soi.ranger(cle, valeur)
#|
#|     def ranger(soi, cle, valeur):
#|         si non (cle dans soi.valeurs):
#|             soi.cles_triees.ajouter(cle)
#|         soi.valeurs[cle] = valeur
#|
#|     def obtenir(soi, cle, defaut=Rien):
#|         retourner soi.valeurs.obtenir(cle, defaut)
#|
#|     def contient(soi, cle):
#|         retourner cle dans soi.valeurs
#|
#|     def retirer(soi, cle):
#|         si non (cle dans soi.valeurs):
#|             retourner Faux
#|         soi.valeurs.extraire(cle)
#|         soi.cles_triees.retirer(cle)
#|         retourner Vrai
#|
#|     def cles(soi):
#|         retourner soi.cles_triees.elements()
#|
#|     def elements(soi):
#|         resultat = []
#|         pour cle dans soi.cles_triees.elements():
#|             resultat.ajouter((cle, soi.valeurs[cle]))
#|         retourner resultat
#|
#|     def plage_cles(soi, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|         retourner soi.cles_triees.plage(bas, haut, bas_inclus, haut_inclus)
#|
#|     def taille(soi):
#|         retourner longueur(soi.valeurs)
#|
#|     def __len__(soi):
#|         retourner longueur(soi.valeurs)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
