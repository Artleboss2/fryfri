#@@FRYFRI:PAQUET matrices@@
# ==========================================================================
# FRYFRI — paquet « matrices »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/matrices/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer matrices » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_matrices():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "matrices")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "matrices.fy")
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

installer_matrices()
afficher("Paquet « matrices » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER matrices.fy@@
#| """Paquet matrices : calcul matriciel et algèbre linéaire en Frython pur.
#|
#| Inspiré de numpy, sans dépendance externe. Les matrices sont des listes de
#| listes de nombres (lignes puis colonnes).
#|
#| Utilisation :
#|     importer matrices
#|     a = [[1, 2], [3, 4]]
#|     afficher(matrices.determinant(a))
#| """
#|
#|
#| def dimensions(m):
#|     """Renvoie le couple (nombre de lignes, nombre de colonnes)."""
#|     si type(m) != type([]):
#|         lever ErreurType("une matrice doit être une liste de lignes")
#|     si longueur(m) == 0:
#|         retourner (0, 0)
#|     colonnes = longueur(m[0])
#|     pour ligne dans m:
#|         si type(ligne) != type([]):
#|             lever ErreurType("chaque ligne doit être une liste")
#|         si longueur(ligne) != colonnes:
#|             lever ErreurValeur("matrice irrégulière : toutes les lignes doivent avoir la même longueur")
#|     retourner (longueur(m), colonnes)
#|
#|
#| def est_carree(m):
#|     """Indique si la matrice est carrée et non vide."""
#|     lignes, colonnes = dimensions(m)
#|     retourner lignes > 0 et lignes == colonnes
#|
#|
#| def _verifier_carree(m, nom="matrice"):
#|     si non est_carree(m):
#|         lever ErreurValeur(nom + " carrée requise")
#|
#|
#| def _verifier_meme_dimensions(a, b):
#|     la, ca = dimensions(a)
#|     lb, cb = dimensions(b)
#|     si la != lb ou ca != cb:
#|         lever ErreurValeur("dimensions incompatibles : (" + chaine(la) + "×" + chaine(ca) + ") et (" + chaine(lb) + "×" + chaine(cb) + ")")
#|
#|
#| def copier(m):
#|     """Renvoie une copie indépendante de la matrice."""
#|     dimensions(m)
#|     retourner [ligne[:] pour ligne dans m]
#|
#|
#| def zeros(lignes, colonnes):
#|     """Crée une matrice remplie de zéros."""
#|     si lignes < 0 ou colonnes < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner [[0 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def uns(lignes, colonnes):
#|     """Crée une matrice remplie de uns."""
#|     si lignes < 0 ou colonnes < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner [[1 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def identite(n):
#|     """Crée la matrice identité de taille n."""
#|     si n <= 0:
#|         lever ErreurValeur("la taille doit être strictement positive")
#|     resultat = zeros(n, n)
#|     pour i dans intervalle(n):
#|         resultat[i][i] = 1
#|     retourner resultat
#|
#|
#| def diagonale(valeurs):
#|     """Crée une matrice diagonale à partir d'une liste de valeurs."""
#|     n = longueur(valeurs)
#|     resultat = zeros(n, n)
#|     pour i dans intervalle(n):
#|         resultat[i][i] = valeurs[i]
#|     retourner resultat
#|
#|
#| def additionner(a, b):
#|     """Additionne deux matrices de mêmes dimensions."""
#|     _verifier_meme_dimensions(a, b)
#|     la, ca = dimensions(a)
#|     resultat = zeros(la, ca)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(ca):
#|             resultat[i][j] = a[i][j] + b[i][j]
#|     retourner resultat
#|
#|
#| def soustraire(a, b):
#|     """Soustrait la matrice b de la matrice a."""
#|     _verifier_meme_dimensions(a, b)
#|     la, ca = dimensions(a)
#|     resultat = zeros(la, ca)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(ca):
#|             resultat[i][j] = a[i][j] - b[i][j]
#|     retourner resultat
#|
#|
#| def multiplier_scalaire(a, k):
#|     """Multiplie chaque élément de la matrice par un nombre k."""
#|     la, ca = dimensions(a)
#|     resultat = zeros(la, ca)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(ca):
#|             resultat[i][j] = a[i][j] * k
#|     retourner resultat
#|
#|
#| def multiplier(a, b):
#|     """Produit matriciel classique de a (l×m) par b (m×n)."""
#|     la, ca = dimensions(a)
#|     lb, cb = dimensions(b)
#|     si ca != lb:
#|         lever ErreurValeur("produit impossible : " + chaine(ca) + " colonnes contre " + chaine(lb) + " lignes")
#|     resultat = zeros(la, cb)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(cb):
#|             total = 0
#|             pour k dans intervalle(ca):
#|                 total += a[i][k] * b[k][j]
#|             resultat[i][j] = total
#|     retourner resultat
#|
#|
#| def transposer(m):
#|     """Renvoie la transposée de la matrice."""
#|     lignes, colonnes = dimensions(m)
#|     resultat = zeros(colonnes, lignes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             resultat[j][i] = m[i][j]
#|     retourner resultat
#|
#|
#| def trace(m):
#|     """Renvoie la trace (somme de la diagonale) d'une matrice carrée."""
#|     _verifier_carree(m)
#|     total = 0
#|     pour i dans intervalle(longueur(m)):
#|         total += m[i][i]
#|     retourner total
#|
#|
#| def produit_scalaire(u, v):
#|     """Renvoie le produit scalaire de deux vecteurs."""
#|     si longueur(u) != longueur(v):
#|         lever ErreurValeur("les vecteurs doivent avoir la même longueur")
#|     total = 0
#|     pour i dans intervalle(longueur(u)):
#|         total += u[i] * v[i]
#|     retourner total
#|
#|
#| def norme(v):
#|     """Renvoie la norme euclidienne d'un vecteur."""
#|     retourner produit_scalaire(v, v) ** 0.5
#|
#|
#| def appliquer(a, v):
#|     """Multiplie une matrice par un vecteur colonne."""
#|     la, ca = dimensions(a)
#|     si longueur(v) != ca:
#|         lever ErreurValeur("le vecteur doit avoir " + chaine(ca) + " composantes")
#|     resultat = []
#|     pour i dans intervalle(la):
#|         total = 0
#|         pour j dans intervalle(ca):
#|             total += a[i][j] * v[j]
#|         resultat.ajouter(total)
#|     retourner resultat
#|
#|
#| def mineur(m, ligne, colonne):
#|     """Renvoie la sous-matrice obtenue en retirant une ligne et une colonne."""
#|     lignes, colonnes = dimensions(m)
#|     si ligne < 0 ou ligne >= lignes ou colonne < 0 ou colonne >= colonnes:
#|         lever ErreurValeur("indice hors limites pour le mineur")
#|     resultat = []
#|     pour i dans intervalle(lignes):
#|         si i == ligne:
#|             continuer
#|         nouvelle = []
#|         pour j dans intervalle(colonnes):
#|             si j != colonne:
#|                 nouvelle.ajouter(m[i][j])
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def determinant(m):
#|     """Calcule le déterminant d'une matrice carrée (élimination de Gauss)."""
#|     _verifier_carree(m)
#|     n = longueur(m)
#|     si n == 1:
#|         retourner m[0][0]
#|     copie = [[decimal(m[i][j]) pour j dans intervalle(n)] pour i dans intervalle(n)]
#|     signe = 1
#|     det = 1.0
#|     pour col dans intervalle(n):
#|         pivot = col
#|         pour i dans intervalle(col + 1, n):
#|             si absolu(copie[i][col]) > absolu(copie[pivot][col]):
#|                 pivot = i
#|         si absolu(copie[pivot][col]) < 1e-12:
#|             retourner 0
#|         si pivot != col:
#|             temporaire = copie[col]
#|             copie[col] = copie[pivot]
#|             copie[pivot] = temporaire
#|             signe = -signe
#|         det *= copie[col][col]
#|         pour i dans intervalle(col + 1, n):
#|             facteur = copie[i][col] / copie[col][col]
#|             si facteur != 0:
#|                 pour j dans intervalle(col + 1, n):
#|                     copie[i][j] -= facteur * copie[col][j]
#|     retourner det * signe
#|
#|
#| def cofacteur(m, ligne, colonne):
#|     """Calcule le cofacteur (i, j) d'une matrice carrée."""
#|     _verifier_carree(m)
#|     sous = mineur(m, ligne, colonne)
#|     signe = 1
#|     si (ligne + colonne) % 2 == 1:
#|         signe = -1
#|     retourner signe * determinant(sous)
#|
#|
#| def inverse(m):
#|     """Calcule l'inverse d'une matrice carrée par la méthode de Gauss-Jordan."""
#|     _verifier_carree(m)
#|     n = longueur(m)
#|     augmentee = []
#|     pour i dans intervalle(n):
#|         ligne = [decimal(m[i][j]) pour j dans intervalle(n)]
#|         pour j dans intervalle(n):
#|             si i == j:
#|                 ligne.ajouter(1.0)
#|             sinon:
#|                 ligne.ajouter(0.0)
#|         augmentee.ajouter(ligne)
#|     pour col dans intervalle(n):
#|         pivot = col
#|         pour i dans intervalle(col + 1, n):
#|             si absolu(augmentee[i][col]) > absolu(augmentee[pivot][col]):
#|                 pivot = i
#|         si absolu(augmentee[pivot][col]) < 1e-12:
#|             lever ErreurValeur("matrice singulière : inverse impossible")
#|         si pivot != col:
#|             temporaire = augmentee[col]
#|             augmentee[col] = augmentee[pivot]
#|             augmentee[pivot] = temporaire
#|         diviseur = augmentee[col][col]
#|         pour j dans intervalle(2 * n):
#|             augmentee[col][j] /= diviseur
#|         pour i dans intervalle(n):
#|             si i == col:
#|                 continuer
#|             facteur = augmentee[i][col]
#|             si facteur != 0:
#|                 pour j dans intervalle(2 * n):
#|                     augmentee[i][j] -= facteur * augmentee[col][j]
#|     resultat = []
#|     pour i dans intervalle(n):
#|         ligne = []
#|         pour j dans intervalle(n):
#|             valeur = augmentee[i][n + j]
#|             si absolu(valeur) < 1e-12:
#|                 valeur = 0.0
#|             ligne.ajouter(arrondir(valeur, 10))
#|         resultat.ajouter(ligne)
#|     retourner resultat
#|
#|
#| def resoudre(a, b):
#|     """Résout le système linéaire a·x = b et renvoie le vecteur x."""
#|     _verifier_carree(a)
#|     n = longueur(a)
#|     si longueur(b) != n:
#|         lever ErreurValeur("le second membre doit avoir " + chaine(n) + " valeurs")
#|     copie = [[decimal(a[i][j]) pour j dans intervalle(n)] for i dans intervalle(n)]
#|     second = [decimal(valeur) for valeur in b]
#|     pour col dans intervalle(n):
#|         pivot = col
#|         pour i dans intervalle(col + 1, n):
#|             si absolu(copie[i][col]) > absolu(copie[pivot][col]):
#|                 pivot = i
#|         si absolu(copie[pivot][col]) < 1e-12:
#|             lever ErreurValeur("système singulier : aucune solution unique")
#|         si pivot != col:
#|             temporaire = copie[col]
#|             copie[col] = copie[pivot]
#|             copie[pivot] = temporaire
#|             valeur = second[col]
#|             second[col] = second[pivot]
#|             second[pivot] = valeur
#|         pour i dans intervalle(col + 1, n):
#|             facteur = copie[i][col] / copie[col][col]
#|             si facteur != 0:
#|                 pour j dans intervalle(col, n):
#|                     copie[i][j] -= facteur * copie[col][j]
#|                 second[i] -= facteur * second[col]
#|     solution = [0.0 pour i dans intervalle(n)]
#|     pour i dans intervalle(n - 1, -1, -1):
#|         total = second[i]
#|         pour j dans intervalle(i + 1, n):
#|             total -= copie[i][j] * solution[j]
#|         solution[i] = total / copie[i][i]
#|     retourner solution
#|
#|
#| def puissance(m, n):
#|     """Élève une matrice carrée à une puissance entière positive ou nulle."""
#|     _verifier_carree(m)
#|     si type(n) != type(1) ou n < 0:
#|         lever ErreurValeur("la puissance doit être un entier positif ou nul")
#|     resultat = identite(longueur(m))
#|     base = copier(m)
#|     exposant = n
#|     tantque exposant > 0:
#|         si exposant % 2 == 1:
#|             resultat = multiplier(resultat, base)
#|         exposant = exposant // 2
#|         si exposant > 0:
#|             base = multiplier(base, base)
#|     retourner resultat
#|
#|
#| def presque_egal(a, b, tolerance=1e-9):
#|     """Compare deux nombres avec une tolérance."""
#|     retourner absolu(a - b) <= tolerance
#|
#|
#| def est_symetrique(m):
#|     """Indique si une matrice carrée est symétrique."""
#|     si non est_carree(m):
#|         retourner Faux
#|     n = longueur(m)
#|     pour i dans intervalle(n):
#|         pour j dans intervalle(i + 1, n):
#|             si non presque_egal(m[i][j], m[j][i]):
#|                 retourner Faux
#|     retourner Vrai
#|
#|
#| def est_egale(a, b, tolerance=1e-9):
#|     """Compare deux matrices élément par élément avec une tolérance."""
#|     la, ca = dimensions(a)
#|     lb, cb = dimensions(b)
#|     si la != lb ou ca != cb:
#|         retourner Faux
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(ca):
#|             si non presque_egal(a[i][j], b[i][j], tolerance):
#|                 retourner Faux
#|     retourner Vrai
#|
#|
#| def somme_ligne(m, indice):
#|     """Somme les éléments d'une ligne."""
#|     lignes, colonnes = dimensions(m)
#|     si indice < 0 ou indice >= lignes:
#|         lever ErreurValeur("indice de ligne hors limites")
#|     total = 0
#|     pour j dans intervalle(colonnes):
#|         total += m[indice][j]
#|     retourner total
#|
#|
#| def somme_colonne(m, indice):
#|     """Somme les éléments d'une colonne."""
#|     lignes, colonnes = dimensions(m)
#|     si indice < 0 ou indice >= colonnes:
#|         lever ErreurValeur("indice de colonne hors limites")
#|     total = 0
#|     pour i dans intervalle(lignes):
#|         total += m[i][indice]
#|     retourner total
#|
#|
#| def arrondir_matrice(m, decimales=2):
#|     """Arrondit tous les éléments d'une matrice."""
#|     lignes, colonnes = dimensions(m)
#|     resultat = zeros(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             resultat[i][j] = arrondir(m[i][j], decimales)
#|     retourner resultat
#|
#|
#| def formater(m, decimales=2, largeur=9):
#|     """Formate une matrice en texte aligné, une ligne par ligne."""
#|     lignes, colonnes = dimensions(m)
#|     morceaux = []
#|     pour i dans intervalle(lignes):
#|         cellules = []
#|         pour j dans intervalle(colonnes):
#|             cellules.ajouter(chaine(arrondir(m[i][j], decimales)).aligner_droite(largeur))
#|         morceaux.ajouter(" ".joindre(cellules))
#|     retourner "\n".joindre(morceaux)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
