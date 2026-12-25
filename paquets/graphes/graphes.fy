#@@FRYFRI:PAQUET graphes@@
# ==========================================================================
# FRYFRI — paquet « graphes »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/graphes/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer graphes » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_graphes():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "graphes")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "graphes.fy")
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

installer_graphes()
afficher("Paquet « graphes » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER graphes.fy@@
#| """Paquet graphes : graphes, parcours et plus courts chemins en Frython pur.
#|
#| Inspiré de networkx, sans dépendance externe. Un graphe est un dictionnaire :
#| chaque sommet associe un dictionnaire de ses voisins et de leurs poids.
#| Les fonctions ajouter_arete créent des arêtes non orientées ; ajouter_arc
#| crée un arc orienté.
#|
#| Utilisation :
#|     importer graphes
#|     g = graphes.depuis_aretes([("A", "B"), ("B", "C")])
#|     afficher(graphes.chemin_court(g, "A", "C"))
#| """
#|
#|
#| def _verifier_sommet(graphe, sommet):
#|     si non (sommet dans graphe):
#|         lever ErreurValeur("sommet inconnu : « " + chaine(sommet) + " »")
#|
#|
#| def creer_graphe():
#|     """Crée un graphe vide."""
#|     retourner {}
#|
#|
#| def ajouter_sommet(graphe, sommet):
#|     """Ajoute un sommet isolé s'il n'existe pas déjà."""
#|     si non (sommet dans graphe):
#|         graphe[sommet] = {}
#|     retourner graphe
#|
#|
#| def ajouter_arete(graphe, a, b, poids=1):
#|     """Ajoute une arête non orientée entre deux sommets."""
#|     si a == b:
#|         lever ErreurValeur("une arête relie deux sommets différents")
#|     si poids <= 0:
#|         lever ErreurValeur("le poids d'une arête doit être strictement positif")
#|     ajouter_sommet(graphe, a)
#|     ajouter_sommet(graphe, b)
#|     graphe[a][b] = poids
#|     graphe[b][a] = poids
#|     retourner graphe
#|
#|
#| def ajouter_arc(graphe, a, b, poids=1):
#|     """Ajoute un arc orienté de a vers b."""
#|     si a == b:
#|         lever ErreurValeur("un arc relie deux sommets différents")
#|     si poids <= 0:
#|         lever ErreurValeur("le poids d'un arc doit être strictement positif")
#|     ajouter_sommet(graphe, a)
#|     ajouter_sommet(graphe, b)
#|     graphe[a][b] = poids
#|     retourner graphe
#|
#|
#| def depuis_aretes(liste_aretes):
#|     """Construit un graphe non orienté depuis une liste de couples ou triplets."""
#|     graphe = {}
#|     pour element dans liste_aretes:
#|         si longueur(element) == 2:
#|             ajouter_arete(graphe, element[0], element[1])
#|         sinonsi longueur(element) == 3:
#|             ajouter_arete(graphe, element[0], element[1], element[2])
#|         sinon:
#|             lever ErreurValeur("une arête doit être un couple ou un triplet (a, b, poids)")
#|     retourner graphe
#|
#|
#| def sommets(graphe):
#|     """Renvoie la liste triée des sommets."""
#|     retourner trier(graphe.cles())
#|
#|
#| def voisins(graphe, sommet):
#|     """Renvoie la liste triée des voisins d'un sommet."""
#|     _verifier_sommet(graphe, sommet)
#|     retourner trier(graphe[sommet].cles())
#|
#|
#| def poids(graphe, a, b):
#|     """Renvoie le poids de l'arête ou de l'arc entre a et b."""
#|     _verifier_sommet(graphe, a)
#|     si non (b dans graphe[a]):
#|         lever ErreurValeur("aucune arête entre « " + chaine(a) + " » et « " + chaine(b) + " »")
#|     retourner graphe[a][b]
#|
#|
#| def degre(graphe, sommet):
#|     """Renvoie le nombre de voisins d'un sommet."""
#|     _verifier_sommet(graphe, sommet)
#|     retourner longueur(graphe[sommet])
#|
#|
#| def aretes(graphe):
#|     """Renvoie les arêtes sans doublon, sous forme de triplets (a, b, poids)."""
#|     resultat = []
#|     vus = {}
#|     pour a dans trier(graphe.cles()):
#|         pour b dans trier(graphe[a].cles()):
#|             si (b, a) dans vus:
#|                 continuer
#|             vus[(a, b)] = Vrai
#|             resultat.ajouter((a, b, graphe[a][b]))
#|     retourner resultat
#|
#|
#| def arcs(graphe):
#|     """Renvoie tous les arcs orientés sous forme de triplets (a, b, poids)."""
#|     resultat = []
#|     pour a dans trier(graphe.cles()):
#|         pour b dans trier(graphe[a].cles()):
#|             resultat.ajouter((a, b, graphe[a][b]))
#|     retourner resultat
#|
#|
#| def parcours_largeur(graphe, depart):
#|     """Parcours en largeur : renvoie l'ordre de visite des sommets."""
#|     _verifier_sommet(graphe, depart)
#|     vus = {}
#|     ordre = []
#|     file = [depart]
#|     vus[depart] = Vrai
#|     i = 0
#|     tantque i < longueur(file):
#|         noeud = file[i]
#|         i += 1
#|         ordre.ajouter(noeud)
#|         pour voisin dans trier(graphe[noeud].cles()):
#|             si non (voisin dans vus):
#|                 vus[voisin] = Vrai
#|                 file.ajouter(voisin)
#|     retourner ordre
#|
#|
#| def parcours_profondeur(graphe, depart):
#|     """Parcours en profondeur : renvoie l'ordre de visite des sommets."""
#|     _verifier_sommet(graphe, depart)
#|     vus = {}
#|     ordre = []
#|     pile = [depart]
#|     tantque longueur(pile) > 0:
#|         noeud = pile.extraire()
#|         si noeud dans vus:
#|             continuer
#|         vus[noeud] = Vrai
#|         ordre.ajouter(noeud)
#|         liste_voisins = trier(graphe[noeud].cles())
#|         pour i dans intervalle(longueur(liste_voisins) - 1, -1, -1):
#|             si non (liste_voisins[i] dans vus):
#|                 pile.ajouter(liste_voisins[i])
#|     retourner ordre
#|
#|
#| def distances(graphe, depart):
#|     """Renvoie les distances en nombre d'arêtes depuis un sommet (parcours en largeur)."""
#|     _verifier_sommet(graphe, depart)
#|     resultat = {depart: 0}
#|     file = [depart]
#|     i = 0
#|     tantque i < longueur(file):
#|         noeud = file[i]
#|         i += 1
#|         pour voisin dans trier(graphe[noeud].cles()):
#|             si non (voisin dans resultat):
#|                 resultat[voisin] = resultat[noeud] + 1
#|                 file.ajouter(voisin)
#|     retourner resultat
#|
#|
#| def chemin_court(graphe, depart, arrivee):
#|     """Renvoie un plus court chemin en nombre d'arêtes, ou Rien s'il n'existe pas."""
#|     _verifier_sommet(graphe, depart)
#|     _verifier_sommet(graphe, arrivee)
#|     si depart == arrivee:
#|         retourner [depart]
#|     precedes = {}
#|     vus = {depart: Vrai}
#|     file = [depart]
#|     i = 0
#|     tantque i < longueur(file):
#|         noeud = file[i]
#|         i += 1
#|         pour voisin dans trier(graphe[noeud].cles()):
#|             si voisin dans vus:
#|                 continuer
#|             vus[voisin] = Vrai
#|             precedes[voisin] = noeud
#|             si voisin == arrivee:
#|                 chemin = [arrivee]
#|                 courant = arrivee
#|                 tantque courant != depart:
#|                     courant = precedes[courant]
#|                     chemin.ajouter(courant)
#|                 chemin.inverser()
#|                 retourner chemin
#|             file.ajouter(voisin)
#|     retourner Rien
#|
#|
#| def _dijkstra_complet(graphe, depart):
#|     _verifier_sommet(graphe, depart)
#|     distances_noeuds = {depart: 0}
#|     precedes = {}
#|     visites = {}
#|     tantque longueur(visites) < longueur(graphe):
#|         choisi = Rien
#|         meilleure = Rien
#|         pour sommet dans trier(graphe.cles()):
#|             si sommet dans visites:
#|                 continuer
#|             si sommet dans distances_noeuds:
#|                 valeur = distances_noeuds[sommet]
#|                 si meilleure == Rien ou valeur < meilleure:
#|                     meilleure = valeur
#|                     choisi = sommet
#|         si choisi == Rien:
#|             casser
#|         visites[choisi] = Vrai
#|         pour voisin dans trier(graphe[choisi].cles()):
#|             si voisin dans visites:
#|                 continuer
#|             candidat = meilleure + graphe[choisi][voisin]
#|             si non (voisin dans distances_noeuds) ou candidat < distances_noeuds[voisin]:
#|                 distances_noeuds[voisin] = candidat
#|                 precedes[voisin] = choisi
#|     retourner (distances_noeuds, precedes)
#|
#|
#| def dijkstra(graphe, depart):
#|     """Renvoie les distances minimales pondérées depuis un sommet."""
#|     distances_noeuds, precedes = _dijkstra_complet(graphe, depart)
#|     retourner distances_noeuds
#|
#|
#| def chemin_pondere(graphe, depart, arrivee):
#|     """Renvoie (distance, chemin) pour le plus court chemin pondéré, ou Rien."""
#|     _verifier_sommet(graphe, depart)
#|     _verifier_sommet(graphe, arrivee)
#|     distances_noeuds, precedes = _dijkstra_complet(graphe, depart)
#|     si non (arrivee dans distances_noeuds):
#|         retourner Rien
#|     chemin = [arrivee]
#|     courant = arrivee
#|     tantque courant != depart:
#|         courant = precedes[courant]
#|         chemin.ajouter(courant)
#|     chemin.inverser()
#|     retourner (distances_noeuds[arrivee], chemin)
#|
#|
#| def composantes(graphe):
#|     """Renvoie les composantes connexes d'un graphe non orienté."""
#|     vus = {}
#|     resultat = []
#|     pour depart dans trier(graphe.cles()):
#|         si depart dans vus:
#|             continuer
#|         composante = []
#|         file = [depart]
#|         vus[depart] = Vrai
#|         i = 0
#|         tantque i < longueur(file):
#|             noeud = file[i]
#|             i += 1
#|             composante.ajouter(noeud)
#|             pour voisin dans trier(graphe[noeud].cles()):
#|                 si non (voisin dans vus):
#|                     vus[voisin] = Vrai
#|                     file.ajouter(voisin)
#|         resultat.ajouter(trier(composante))
#|     retourner resultat
#|
#|
#| def est_connecte(graphe):
#|     """Indique si tous les sommets sont dans la même composante connexe."""
#|     retourner longueur(composantes(graphe)) <= 1
#|
#|
#| def _cycle_depuis(graphe, noeud, parent, vus):
#|     vus[noeud] = Vrai
#|     pour voisin dans graphe[noeud].cles():
#|         si voisin == parent:
#|             continuer
#|         si voisin dans vus:
#|             retourner Vrai
#|         si _cycle_depuis(graphe, voisin, noeud, vus):
#|             retourner Vrai
#|     retourner Faux
#|
#|
#| def contient_cycle(graphe):
#|     """Indique si un graphe non orienté contient un cycle."""
#|     vus = {}
#|     pour depart dans trier(graphe.cles()):
#|         si depart dans vus:
#|             continuer
#|         si _cycle_depuis(graphe, depart, Rien, vus):
#|             retourner Vrai
#|     retourner Faux
#|
#|
#| def tri_topologique(graphe):
#|     """Trie les sommets d'un graphe orienté sans cycle (algorithme de Kahn)."""
#|     entrees = {}
#|     pour sommet dans graphe.cles():
#|         entrees[sommet] = 0
#|     pour a dans graphe.cles():
#|         pour b dans graphe[a].cles():
#|             si non (b dans entrees):
#|                 entrees[b] = 0
#|             entrees[b] += 1
#|     prets = []
#|     pour sommet dans trier(entrees.cles()):
#|         si entrees[sommet] == 0:
#|             prets.ajouter(sommet)
#|     ordre = []
#|     tantque longueur(prets) > 0:
#|         noeud = prets.extraire(0)
#|         ordre.ajouter(noeud)
#|         pour voisin dans trier(graphe.obtenir(noeud, {}).cles()):
#|             entrees[voisin] -= 1
#|             si entrees[voisin] == 0:
#|                 prets.ajouter(voisin)
#|                 prets = trier(prets)
#|     si longueur(ordre) < longueur(entrees):
#|         lever ErreurValeur("cycle détecté : tri topologique impossible")
#|     retourner ordre
#|
#|
#| def matrice_adjacence(graphe, ordre=Rien):
#|     """Renvoie la matrice d'adjacence (0/1) du graphe."""
#|     si ordre == Rien:
#|         liste_sommets = trier(graphe.cles())
#|     sinon:
#|         liste_sommets = ordre
#|     n = longueur(liste_sommets)
#|     resultat = []
#|     pour i dans intervalle(n):
#|         ligne = []
#|         pour j dans intervalle(n):
#|             si liste_sommets[j] dans graphe.obtenir(liste_sommets[i], {}):
#|                 ligne.ajouter(1)
#|             sinon:
#|                 ligne.ajouter(0)
#|         resultat.ajouter(ligne)
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
