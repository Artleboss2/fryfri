#@@FRYFRI:PAQUET algorithmes@@
# ==========================================================================
# FRYFRI — paquet « algorithmes »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/algorithmes/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer algorithmes » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_algorithmes():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "algorithmes")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "algorithmes.fy")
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

installer_algorithmes()
afficher("Paquet « algorithmes » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER algorithmes.fy@@
#| """Paquet algorithmes : tris, recherches et arithmétique.
#|
#| Utilisation :
#|     importer algorithmes
#|     afficher(algorithmes.tri_fusion([5, 2, 9, 1]))
#| """
#|
#| de algorithmes.tris importer tri_insertion, tri_bulles, tri_selection, fusionner, tri_fusion, tri_rapide
#| de algorithmes.recherche importer recherche_lineaire, recherche_dichotomique, compter_occurrences, indice_maximum, sous_tableau_maximum, indices_pairs
#| de algorithmes.nombres importer pgcd, ppcm, est_premier, crible_eratosthene, decomposition_premiers, diviseurs, suite_fibonacci
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER nombres.fy@@
#| """Arithmétique : PGCD, PPCM, primalité, crible et diviseurs."""
#|
#|
#| def pgcd(a, b):
#|     """Plus grand commun diviseur de deux entiers."""
#|     a = absolu(a)
#|     b = absolu(b)
#|     tantque b != 0:
#|         a, b = b, a % b
#|     retourner a
#|
#|
#| def ppcm(a, b):
#|     """Plus petit commun multiple de deux entiers."""
#|     si a == 0 ou b == 0:
#|         retourner 0
#|     retourner absolu(a * b) // pgcd(a, b)
#|
#|
#| def est_premier(n):
#|     """Test de primalité par essais successifs jusqu'à la racine carrée."""
#|     si n < 2:
#|         retourner Faux
#|     si n == 2:
#|         retourner Vrai
#|     si n % 2 == 0:
#|         retourner Faux
#|     d = 3
#|     tantque d * d <= n:
#|         si n % d == 0:
#|             retourner Faux
#|         d += 2
#|     retourner Vrai
#|
#|
#| def crible_eratosthene(limite):
#|     """Liste des nombres premiers inférieurs ou égaux à limite."""
#|     si limite < 2:
#|         retourner []
#|     marques = [Vrai] * (limite + 1)
#|     marques[0] = Faux
#|     marques[1] = Faux
#|     p = 2
#|     tantque p * p <= limite:
#|         si marques[p]:
#|             multiple = p * p
#|             tantque multiple <= limite:
#|                 marques[multiple] = Faux
#|                 multiple += p
#|         p += 1
#|     retourner [i pour i dans intervalle(2, limite + 1) si marques[i]]
#|
#|
#| def decomposition_premiers(n):
#|     """Décomposition en facteurs premiers sous forme de liste (facteur, exposant)."""
#|     si n <= 0:
#|         lever ErreurValeur("n doit être strictement positif")
#|     facteurs = []
#|     d = 2
#|     reste = n
#|     tantque d * d <= reste:
#|         si reste % d == 0:
#|             exposant = 0
#|             tantque reste % d == 0:
#|                 reste = reste // d
#|                 exposant += 1
#|             facteurs.ajouter((d, exposant))
#|         d = 3 si d == 2 sinon d + 2
#|     si reste > 1:
#|         facteurs.ajouter((reste, 1))
#|     retourner facteurs
#|
#|
#| def diviseurs(n):
#|     """Liste triée des diviseurs positifs de n."""
#|     si n <= 0:
#|         lever ErreurValeur("n doit être strictement positif")
#|     petits = []
#|     grands = []
#|     d = 1
#|     tantque d * d <= n:
#|         si n % d == 0:
#|             petits.ajouter(d)
#|             si d * d != n:
#|                 grands.ajouter(n // d)
#|         d += 1
#|     grands.inverser()
#|     retourner petits + grands
#|
#|
#| def suite_fibonacci(n):
#|     """Renvoie les n premiers termes de la suite de Fibonacci (0, 1, 1, 2...)."""
#|     si n <= 0:
#|         retourner []
#|     si n == 1:
#|         retourner [0]
#|     termes = [0, 1]
#|     tantque longueur(termes) < n:
#|         termes.ajouter(termes[-1] + termes[-2])
#|     retourner termes
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER recherche.fy@@
#| """Recherches et parcours de listes."""
#|
#|
#| def recherche_lineaire(valeurs, cible):
#|     """Renvoie l'indice de la première occurrence, ou -1."""
#|     pour i dans intervalle(longueur(valeurs)):
#|         si valeurs[i] == cible:
#|             retourner i
#|     retourner -1
#|
#|
#| def recherche_dichotomique(valeurs, cible):
#|     """Recherche dans une liste triée : indice ou -1."""
#|     debut = 0
#|     fin = longueur(valeurs) - 1
#|     tantque debut <= fin:
#|         milieu = (debut + fin) // 2
#|         si valeurs[milieu] == cible:
#|             retourner milieu
#|         sinonsi valeurs[milieu] < cible:
#|             debut = milieu + 1
#|         sinon:
#|             fin = milieu - 1
#|     retourner -1
#|
#|
#| def compter_occurrences(valeurs, cible):
#|     """Compte les éléments égaux à cible."""
#|     total = 0
#|     pour v dans valeurs:
#|         si v == cible:
#|             total += 1
#|     retourner total
#|
#|
#| def indice_maximum(valeurs):
#|     """Indice du premier maximum, ou -1 si la liste est vide."""
#|     si longueur(valeurs) == 0:
#|         retourner -1
#|     meilleur = 0
#|     pour i dans intervalle(1, longueur(valeurs)):
#|         si valeurs[i] > valeurs[meilleur]:
#|             meilleur = i
#|     retourner meilleur
#|
#|
#| def sous_tableau_maximum(valeurs):
#|     """Somme maximale d'un sous-tableau contigu (algorithme de Kadane)."""
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste ne peut pas être vide")
#|     meilleure = valeurs[0]
#|     courante = valeurs[0]
#|     pour i dans intervalle(1, longueur(valeurs)):
#|         si courante + valeurs[i] > valeurs[i]:
#|             courante += valeurs[i]
#|         sinon:
#|             courante = valeurs[i]
#|         si courante > meilleure:
#|             meilleure = courante
#|     retourner meilleure
#|
#|
#| def indices_pairs(valeurs):
#|     """Renvoie les indices des éléments pairs."""
#|     retourner [i pour i dans intervalle(longueur(valeurs)) si valeurs[i] % 2 == 0]
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER tris.fy@@
#| """Algorithmes de tri classiques, sans dépendance externe."""
#|
#|
#| def tri_insertion(valeurs):
#|     """Tri par insertion, O(n²), stable."""
#|     arr = liste(valeurs)
#|     pour i dans intervalle(1, longueur(arr)):
#|         cle = arr[i]
#|         j = i - 1
#|         tantque j >= 0 et arr[j] > cle:
#|             arr[j + 1] = arr[j]
#|             j -= 1
#|         arr[j + 1] = cle
#|     retourner arr
#|
#|
#| def tri_bulles(valeurs):
#|     """Tri à bulles, O(n²)."""
#|     arr = liste(valeurs)
#|     n = longueur(arr)
#|     pour i dans intervalle(n):
#|         echange = Faux
#|         pour j dans intervalle(0, n - i - 1):
#|             si arr[j] > arr[j + 1]:
#|                 arr[j], arr[j + 1] = arr[j + 1], arr[j]
#|                 echange = Vrai
#|         si non echange:
#|             casser
#|     retourner arr
#|
#|
#| def tri_selection(valeurs):
#|     """Tri par sélection, O(n²)."""
#|     arr = liste(valeurs)
#|     n = longueur(arr)
#|     pour i dans intervalle(n):
#|         indice_min = i
#|         pour j dans intervalle(i + 1, n):
#|             si arr[j] < arr[indice_min]:
#|                 indice_min = j
#|         arr[i], arr[indice_min] = arr[indice_min], arr[i]
#|     retourner arr
#|
#|
#| def fusionner(gauche, droite):
#|     """Fusionne deux listes déjà triées."""
#|     resultat = []
#|     i = 0
#|     j = 0
#|     tantque i < longueur(gauche) et j < longueur(droite):
#|         si gauche[i] <= droite[j]:
#|             resultat.ajouter(gauche[i])
#|             i += 1
#|         sinon:
#|             resultat.ajouter(droite[j])
#|             j += 1
#|     resultat.etendre(gauche[i:])
#|     resultat.etendre(droite[j:])
#|     retourner resultat
#|
#|
#| def tri_fusion(valeurs):
#|     """Tri fusion récursif, O(n log n)."""
#|     arr = liste(valeurs)
#|     si longueur(arr) <= 1:
#|         retourner arr
#|     milieu = longueur(arr) // 2
#|     gauche = tri_fusion(arr[:milieu])
#|     droite = tri_fusion(arr[milieu:])
#|     retourner fusionner(gauche, droite)
#|
#|
#| def partitionner(arr, debut, fin):
#|     """Partition Lomuto autour du pivot arr[fin]."""
#|     pivot = arr[fin]
#|     i = debut - 1
#|     pour j dans intervalle(debut, fin):
#|         si arr[j] <= pivot:
#|             i += 1
#|             arr[i], arr[j] = arr[j], arr[i]
#|     arr[i + 1], arr[fin] = arr[fin], arr[i + 1]
#|     retourner i + 1
#|
#|
#| def tri_rapide(valeurs):
#|     """Tri rapide récursif en place, O(n log n) en moyenne."""
#|     arr = liste(valeurs)
#|     _rapide(arr, 0, longueur(arr) - 1)
#|     retourner arr
#|
#|
#| def _rapide(arr, debut, fin):
#|     si debut < fin:
#|         pivot = partitionner(arr, debut, fin)
#|         _rapide(arr, debut, pivot - 1)
#|         _rapide(arr, pivot + 1, fin)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
