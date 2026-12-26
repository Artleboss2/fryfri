#@@FRYFRI:PAQUET iterateurs@@
# ==========================================================================
# FRYFRI — paquet « iterateurs »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/iterateurs/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer iterateurs » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_iterateurs():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "iterateurs")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "iterateurs.fy")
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

installer_iterateurs()
afficher("Paquet « iterateurs » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER iterateurs.fy@@
#| """Paquet iterateurs : combinaisons, chaînes et fenêtres en Frython pur.
#|
#| Inspiré de itertools et more-itertools. Les fonctions acceptent listes, tuples,
#| ensembles, chaînes ou générateurs et renvoient des listes, sauf les fonctions
#| préfixées par « generer_ » qui sont des générateurs paresseux.
#|
#| Utilisation :
#|     importer iterateurs
#|     afficher(iterateurs.fenetre([1, 2, 3, 4], 2))
#| """
#|
#|
#| def _verifier_taille(taille, nom="taille"):
#|     si type(taille) != type(0):
#|         lever ErreurType(nom + " doit être un entier")
#|     si taille <= 0:
#|         lever ErreurValeur(nom + " doit être strictement positif (reçu " + chaine(taille) + ")")
#|
#|
#| def _verifier_k(k, n):
#|     si type(k) != type(0):
#|         lever ErreurType("k doit être un entier")
#|     si k < 0 ou k > n:
#|         lever ErreurValeur("k doit être compris entre 0 et " + chaine(n) + " (reçu " + chaine(k) + ")")
#|
#|
#| def generer_chaines(listes):
#|     """Générateur qui parcourt plusieurs itérables à la suite."""
#|     pour elements dans listes:
#|         pour element dans elements:
#|             rendement element
#|
#|
#| def enchainer(listes):
#|     """Met plusieurs itérables bout à bout dans une liste."""
#|     resultat = []
#|     pour elements dans listes:
#|         pour element dans elements:
#|             resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def zipper_long(listes, valeur_defaut=Rien):
#|     """Zippe plusieurs itérables jusqu'au plus long, en complétant avec valeur_defaut."""
#|     longueurs = []
#|     pour elements dans listes:
#|         longueurs.ajouter(longueur(elements))
#|     maximum_longueur = 0
#|     si longueur(longueurs) > 0:
#|         maximum_longueur = maximum(longueurs)
#|     resultat = []
#|     pour i dans intervalle(maximum_longueur):
#|         ligne = []
#|         pour j dans intervalle(longueur(listes)):
#|             elements = listes[j]
#|             si i < longueur(elements):
#|                 ligne.ajouter(elements[i])
#|             sinon:
#|                 ligne.ajouter(valeur_defaut)
#|         resultat.ajouter(tuple(ligne))
#|     retourner resultat
#|
#|
#| def grouper(elements, taille):
#|     """Découpe un itérable en listes de taille fixe ; la dernière peut être plus courte."""
#|     _verifier_taille(taille)
#|     elements = liste(elements)
#|     resultat = []
#|     i = 0
#|     n = longueur(elements)
#|     tantque i < n:
#|         fin = minimum(i + taille, n)
#|         resultat.ajouter(elements[i:fin])
#|         i = fin
#|     retourner resultat
#|
#|
#| def fenetre(elements, taille, pas=1):
#|     """Fenêtres glissantes de longueur fixe, avec un pas optionnel."""
#|     _verifier_taille(taille)
#|     _verifier_taille(pas, "pas")
#|     elements = liste(elements)
#|     n = longueur(elements)
#|     resultat = []
#|     si n < taille:
#|         retourner resultat
#|     debut = 0
#|     tantque debut + taille <= n:
#|         resultat.ajouter(elements[debut:debut + taille])
#|         debut += pas
#|     retourner resultat
#|
#|
#| def paires(elements):
#|     """Paires d'éléments voisins : (a, b), (b, c), ..."""
#|     elements = liste(elements)
#|     resultat = []
#|     pour i dans intervalle(1, longueur(elements)):
#|         resultat.ajouter((elements[i - 1], elements[i]))
#|     retourner resultat
#|
#|
#| def accumuler(elements, fonction=Rien, initial=Rien):
#|     """Sommes cumulées (ou cumul avec fonction) et valeur initiale facultative."""
#|     elements = liste(elements)
#|     resultat = []
#|     si longueur(elements) == 0 et initial == Rien:
#|         retourner resultat
#|     si initial != Rien:
#|         courant = initial
#|         resultat.ajouter(courant)
#|         debut = 0
#|     sinon:
#|         courant = elements[0]
#|         resultat.ajouter(courant)
#|         debut = 1
#|     pour i dans intervalle(debut, longueur(elements)):
#|         valeur = elements[i]
#|         si fonction == Rien:
#|             courant = courant + valeur
#|         sinon:
#|             courant = fonction(courant, valeur)
#|         resultat.ajouter(courant)
#|     retourner resultat
#|
#|
#| def produit_cartesien(*listes):
#|     """Produit cartésien de plusieurs itérables, dans l'ordre lexicographique."""
#|     converties = []
#|     pour elements dans listes:
#|         converties.ajouter(liste(elements))
#|     si longueur(converties) == 0:
#|         retourner [()]
#|     pour elements dans converties:
#|         si longueur(elements) == 0:
#|             retourner []
#|     resultat = [()]
#|     pour elements dans converties:
#|         nouveau = []
#|         pour base dans resultat:
#|             pour valeur dans elements:
#|                 nouveau.ajouter(base + (valeur,))
#|         resultat = nouveau
#|     retourner resultat
#|
#|
#| def combinaisons(elements, k):
#|     """Combinaisons de k éléments, sans répétition, par indices croissants."""
#|     elements = liste(elements)
#|     n = longueur(elements)
#|     _verifier_k(k, n)
#|     si k == 0:
#|         retourner [()]
#|     resultat = []
#|     indices = []
#|     pour i dans intervalle(k):
#|         indices.ajouter(i)
#|     tantque Vrai:
#|         courant = []
#|         pour i dans indices:
#|             courant.ajouter(elements[i])
#|         resultat.ajouter(tuple(courant))
#|         i = k - 1
#|         tantque i >= 0 et indices[i] == i + n - k:
#|             i -= 1
#|         si i < 0:
#|             retourner resultat
#|         indices[i] += 1
#|         pour j dans intervalle(i + 1, k):
#|             indices[j] = indices[j - 1] + 1
#|     retourner resultat
#|
#|
#| def permutations(elements, k=Rien):
#|     """Permutations de k éléments (toutes les permutations si k est omis)."""
#|     elements = liste(elements)
#|     n = longueur(elements)
#|     si k == Rien:
#|         k = n
#|     _verifier_k(k, n)
#|     si k == 0:
#|         retourner [()]
#|     resultat = []
#|     choix = []
#|     utilises = []
#|     pour i dans intervalle(n):
#|         utilises.ajouter(Faux)
#|
#|     def explorer():
#|         si longueur(choix) == k:
#|             resultat.ajouter(tuple(choix))
#|             retourner
#|         pour i dans intervalle(n):
#|             si non utilises[i]:
#|                 utilises[i] = Vrai
#|                 choix.ajouter(elements[i])
#|                 explorer()
#|                 choix.extraire()
#|                 utilises[i] = Faux
#|
#|     explorer()
#|     retourner resultat
#|
#|
#| def groupes_consecutifs(elements, cle=Rien):
#|     """Regroupe les éléments voisins qui ont la même clé."""
#|     resultat = []
#|     cles = []
#|     pour element dans elements:
#|         k = element
#|         si cle != Rien:
#|             k = cle(element)
#|         si longueur(cles) == 0 ou cles[longueur(cles) - 1] != k:
#|             cles.ajouter(k)
#|             resultat.ajouter([k, [element]])
#|         sinon:
#|             resultat[longueur(resultat) - 1][1].ajouter(element)
#|     retourner resultat
#|
#|
#| def partitionner(elements, predicat):
#|     """Sépare les éléments en deux listes : ceux qui vérifient le prédicat, puis les autres."""
#|     vrais = []
#|     faux = []
#|     pour element dans elements:
#|         si predicat(element):
#|             vrais.ajouter(element)
#|         sinon:
#|             faux.ajouter(element)
#|     retourner (vrais, faux)
#|
#|
#| def uniques(elements):
#|     """Éléments uniques dans leur ordre d'apparition (hashables)."""
#|     vus = {}
#|     resultat = []
#|     pour element dans elements:
#|         si non (element dans vus):
#|             vus[element] = Vrai
#|             resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def aplatir(elements):
#|     """Aplatit un seul niveau : [[1, 2], [3]] devient [1, 2, 3]."""
#|     resultat = []
#|     pour element dans elements:
#|         si type(element) == type([]):
#|             pour valeur dans element:
#|                 resultat.ajouter(valeur)
#|         sinon:
#|             resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def aplatir_profond(elements):
#|     """Aplatit récursivement les listes et tuples imbriqués."""
#|     resultat = []
#|     pour element dans elements:
#|         si type(element) == type([]) ou type(element) == type(()):
#|             pour valeur dans aplatir_profond(element):
#|                 resultat.ajouter(valeur)
#|         sinon:
#|             resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def cycle(elements, repetitions):
#|     """Répète un itérable un nombre donné de fois."""
#|     si type(repetitions) != type(0):
#|         lever ErreurType("repetitions doit être un entier")
#|     si repetitions < 0:
#|         lever ErreurValeur("repetitions doit être positif ou nul")
#|     base = liste(elements)
#|     resultat = []
#|     pour i dans intervalle(repetitions):
#|         pour element dans base:
#|             resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def compter(elements):
#|     """Compte les occurrences dans un dictionnaire, en un seul passage."""
#|     compteur = {}
#|     pour element dans elements:
#|         si element dans compteur:
#|             compteur[element] += 1
#|         sinon:
#|             compteur[element] = 1
#|     retourner compteur
#|
#|
#| def premier(elements, defaut=Rien):
#|     """Premier élément ou defaut si l'itérable est vide."""
#|     pour element dans elements:
#|         retourner element
#|     retourner defaut
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
